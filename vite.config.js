import { defineConfig } from "vite";
import react from "@vitejs/plugin-react";

// GitHub Pages needs a repository base path; Capacitor and local builds use relative assets.
const base = process.env.GITHUB_PAGES === "true" ? "/agent-banking/" : "./";

export default defineConfig({ base, plugins: [react()] });
