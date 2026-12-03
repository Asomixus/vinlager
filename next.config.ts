import type { NextConfig } from "next";

const nextConfig: NextConfig = {
  // Minimalt kjøreoppsett for Docker-imaget (.next/standalone)
  output: "standalone",
  // Lokal database og bilder skal aldri med i bygget (de ligger i volumet /data)
  outputFileTracingExcludes: { "/*": ["./data/**/*"] },
  serverExternalPackages: ["better-sqlite3"],
  experimental: {
    serverActions: {
      // Bilder komprimeres på klienten før opplasting; dette er kun margin
      bodySizeLimit: "3mb",
    },
  },
};

export default nextConfig;
