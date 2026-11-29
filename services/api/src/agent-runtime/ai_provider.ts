import type { Env } from '../api_types';
import { GroqProvider } from './groq_provider';
import type { AiCompletion, AiProvider } from './types';

const defaultGroqModel = 'llama-3.1-8b-instant';
const workersModel = '@cf/meta/llama-3.1-8b-instruct-fp8';
const responseFields: Record<string, string> = {
  AccountsDecision: 'Fields: decision (no_action, prepare_reminder, send_reminder, clarification, record_customer_update, escalation, failure), confidence (high, medium, low), approvalRequired (boolean), optional message and reason (strings).',
  EmailDecision: 'Fields: decision (reply, draft_for_approval, clarification, escalation, no_response, human_takeover, failure), category (enquiry, support, complaint, sales, payment_accounts, appointment, partnership, tender_procurement, spam_irrelevant, unclear), urgency (normal, priority, escalation_required), confidence (high, medium, low), optional subject and body (strings), approvalRequired and humanInputRequired (booleans). A reply or draft requires a body.',
  TenderDecision: 'Fields: decision (no_action, shortlist, not_suitable, request_information, prepare_workspace, prepare_draft, request_approval, escalate, failure), confidence (number 0 to 1), reason (string), and missingInformation (array of strings).',
  WhatsAppDecision: 'Fields: decision (reply, clarification, escalation, no_response, failure), confidence (high, medium, low), message (required for reply or clarification), optional escalationReason, and tools (array of objects with name and arguments; use an empty array if no tool is required).',
  VoiceDecision: 'Fields: action (answer, ask_clarification, capture_lead, capture_message, appointment_request, escalate, transfer_required, no_action, failure), category (string), urgency (normal, priority, escalation_required), response and summary (strings), optional escalationReason (string).',
};
function withResponseFields<T extends { system: string; schema: string }>(request: T): T {
  const fields = responseFields[request.schema];
  return fields ? { ...request, system: `${request.system} Return a ${request.schema} JSON object. ${fields}` } : request;
}

type Messages = { system: string; messages: Array<{ role: string; content: string }> };
type ConfiguredProvider = Required<AiProvider> & { name: string; model: string };

export function configuredAiProvider(env: Env): ConfiguredProvider | null {
  const key = env.AI_API_KEY?.trim();
  if (key) {
    const model = env.AI_MODEL?.trim() || defaultGroqModel;
    const groq = new GroqProvider(key, model);
    return {
      name: 'groq',
      model,
      complete: (request) => groq.complete(request),
      completeStructured: (request) => groq.completeStructured(withResponseFields(request)),
    };
  }

  const runAi = env.AI?.run?.bind(env.AI);
  if (!runAi) return null;
  const run = async (request: Messages, structured = false) => {
    const result = await runAi(workersModel, {
      messages: [{ role: 'system', content: request.system }, ...request.messages],
      temperature: 0.1,
      max_tokens: 1024,
      ...(structured ? { response_format: { type: 'json_object' } } : {}),
    }).catch(() => {
      throw new Error('WORKERS_AI_REQUEST_FAILED');
    }) as {
      response?: unknown;
      usage?: { prompt_tokens?: number; completion_tokens?: number; total_tokens?: number };
    };
    const response = result?.response;
    const content = typeof response === 'string'
      ? response.trim()
      : structured && response && typeof response === 'object'
        ? JSON.stringify(response)
        : '';
    if (!content) throw new Error('AI provider returned an empty response.');
    return { content, usage: result.usage };
  };

  return {
    name: 'workers_ai',
    model: workersModel,
    complete: async (request) => (await run(request)).content,
    completeStructured: async (request): Promise<AiCompletion> => {
      const { content, usage } = await run(withResponseFields(request), true);
      let structuredOutput: unknown;
      try {
        structuredOutput = JSON.parse(content);
      } catch {
        throw new Error('AI provider returned malformed structured output.');
      }
      if (!structuredOutput || typeof structuredOutput !== 'object' || Array.isArray(structuredOutput)) {
        throw new Error('AI provider returned invalid structured output.');
      }
      return {
        content,
        structuredOutput,
        provider: 'workers_ai',
        model: workersModel,
        usage: usage && {
          inputTokens: usage.prompt_tokens,
          outputTokens: usage.completion_tokens,
          totalTokens: usage.total_tokens,
        },
      };
    },
  };
}
