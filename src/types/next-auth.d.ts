import "next-auth";
declare module "next-auth" {
  interface Session { user: { id_usuario: string; name?: string | null; email?: string | null; papeis: any[] } }
}

