import "dotenv/config";
import { defineConfig } from "prisma/config";

export default defineConfig({
  schema: "prisma/schema.prisma",
  migrations: {
    path: "prisma/migrations",
  },
  datasource: {
    // Prisma also loads this config during `prisma generate`, which can run
    // before DATABASE_URL is available (for example via postinstall). The real
    // connection string is used by migrate commands and at runtime.
    url: process.env.DATABASE_URL || "postgresql://localhost:5432/medaris?schema=public",
  },
});
