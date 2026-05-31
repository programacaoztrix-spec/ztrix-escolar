import { PrismaClient } from "@prisma/client";
const g = globalThis as any;
export const prisma = g.prisma ?? new PrismaClient({ log: ["error"] });
if (process.env.NODE_ENV !== "production") g.prisma = prisma;
export default prisma;

