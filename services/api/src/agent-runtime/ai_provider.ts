import type { Env } from '../api_types';
import { GroqProvider } from './groq_provider';
import type { AiCompletion, AiProvider } from './types';

const defaultGroqModel = 'llama-3.1-8b-instant';
const workersModels = [
  '@cf/meta/llama-3.3-70b-instruct-fp8-fast',
  '@cf/ibm-granite/granite-4.0-h-micro',
] as const;

function providerErrorCode(error: unknown): string {
  if (!error || typeof error !== 'object') return 'unknown';
  const value = error as { code?: unknown; message?: unknown };
  if (/^\d{3,6}$/.test(String(value.code ?? ''))) return String(value.code);
  const message = typeof value.message === 'string' ? value.message : '';
  return message.match(/^\s*(\d{3,6})\s*:/)?.[1]
    ?? (/quota|rate.limit|daily limit/i.test(message) ? 'quota' : 'unknown');
}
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
      completeWithUsage: (request) => groq.completeWithUsage(request),
      completeStructured: (request) => groq.completeStructured(withResponseFields(request)),
    };
  }

  const ai = env.AI;
  if (!ai?.run) return null;
  let selectedModel: string = workersModels[0];

  const run = async (request: Messages, structured = false) => {
    for (const model of workersModels) {
      try {
        const result = await ai.run!(model, {
          messages: [{ role: 'system', content: request.system }, ...request.messages],
          temperature: 0.1,
          max_tokens: 1024,
          ...(structured ? { response_format: { type: 'json_object' } } : {}),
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
        if (!content) {
          console.warn('workers_ai_empty_response', { model });
          continue;
        }
        let structuredOutput: unknown;
        if (structured) {
          try { structuredOutput = JSON.parse(content); } catch { structuredOutput = null; }
          if (!structuredOutput || typeof structuredOutput !== 'object' || Array.isArray(structuredOutput)) {
            console.warn('workers_ai_invalid_json', { model });
            continue;
          }
        }
        selectedModel = model;
        return { content, structuredOutput, usage: result.usage, model };
      } catch (error) {
        const code = providerErrorCode(error);
        console.warn('workers_ai_request_failed', { model, code });
        if (code === '429' || code === 'quota') break;
      }
    }
    throw new Error('WORKERS_AI_REQUEST_FAILED');
  };

  return {
    name: 'workers_ai',
    get model() { return selectedModel; },
    complete: async (request) => (await run(request)).content,
    completeWithUsage: async (request): Promise<AiCompletion> => {
      const { content, usage, model } = await run(request);
      return { content, provider: 'workers_ai', model, usage: usage && { inputTokens: usage.prompt_tokens, outputTokens: usage.completion_tokens, totalTokens: usage.total_tokens } };
    },
    completeStructured: async (request): Promise<AiCompletion> => {
      const { content, structuredOutput, usage, model } = await run(withResponseFields(request), true);
      return {
        content,
        structuredOutput,
        provider: 'workers_ai',
        model,
        usage: usage && {
          inputTokens: usage.prompt_tokens,
          outputTokens: usage.completion_tokens,
          totalTokens: usage.total_tokens,
        },
      };
    },
  };
}

export async function tryStructuredCompletion(
  provider: ConfiguredProvider | null,
  request: Parameters<ConfiguredProvider['completeStructured']>[0],
): Promise<AiCompletion | null> {
  if (!provider) return null;
  try {
    return await provider.completeStructured(request);
  } catch {
    console.warn('agent_structured_completion_unavailable', { schema: request.schema, provider: provider.name });
    return null;
  }
}
