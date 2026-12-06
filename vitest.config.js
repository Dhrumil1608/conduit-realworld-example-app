import react from "@vitejs/plugin-react-swc";
import { defineConfig } from "vitest/config";

export default defineConfig({
  test: {
    projects: [
      {
        test: {
          name: "backend",
          include: ["backend/**/*.test.js"],
          globals: true,
          environment: "node",
        },
      },
      {
        plugins: [react()],
        test: {
          name: "frontend",
          include: ["frontend/**/*.test.{js,jsx,ts,tsx}"],
          globals: true,
          environment: "jsdom",
          setupFiles: ["frontend/src/setupTests.js"],
          css: true,
        },
      },
    ],
  },
});