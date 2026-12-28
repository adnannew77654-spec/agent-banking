import { CapacitorConfig } from "@capacitor/cli";

const config: CapacitorConfig = {
  appId: "com.agentbanking.app",
  appName: "Agent Banking",
  webDir: "dist",
  bundledWebRuntime: false,
  android: {
    backgroundColor: "#090d18"
  }
};

export default config;
