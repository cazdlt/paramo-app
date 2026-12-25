import { defineConfig } from "cf/config";

export default defineConfig({
	worker: {
		name: "paramo-site",
		compatibilityDate: "2026-12-22",
		workersDev: false,
		previewUrls: false,
		observability: {
			enabled: true,
			headSamplingRate: 1,
			logs: {
				enabled: true,
				headSamplingRate: 1,
				persist: true,
				invocationLogs: true,
			},
			traces: {
				enabled: true,
				persist: true,
				headSamplingRate: 1,
			},
		},
		assets: {
			htmlHandling: "auto-trailing-slash",
			notFoundHandling: "404-page",
		},
	},
});
