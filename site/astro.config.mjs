// @ts-check
import { defineConfig } from "astro/config";

// Served from GitHub Pages as a project site: https://miyako.github.io/4d-demo-calibra-ai/
export default defineConfig({
	site: "https://miyako.github.io",
	base: "/4d-demo-calibra-ai",
	trailingSlash: "always",
});
