{{flutter_js}}
{{flutter_build_config}}

const flutterConfig = {
  canvasKitBaseUrl: new URL('canvaskit/', document.baseURI).href,
};

_flutter.loader
  .load({ config: flutterConfig })
  .then((engineInitializer) => engineInitializer.initializeEngine(flutterConfig))
  .then((appRunner) => appRunner.runApp())
  .catch((error) => {
    console.error('OG Workforce startup failed', error);
    window.dispatchEvent(new Event('workforce-startup-error'));
  });
