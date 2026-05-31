import { PrismaClient } from "@prisma/client";
import { hash } from "bcryptjs";
const prisma = new PrismaClient();
async function main() {
  const escola = await prisma.escola.upsert({
    where: { cnpj: "00000000000000" }, update: {},
    create: { nome: "Escola Ztrix", cnpj: "00000000000000", email: "contato@ztrix.com.br" },
  });
  const unidade = await prisma.unidade.upsert({
    where: { id_unidade: "unidade-sede-001" }, update: {},
    create: { id_unidade: "unidade-sede-001", id_escola: escola.id_escola, nome: "Unidade Sede", codigo: "SEDE" },
  });
  const senhaHash = await hash("Admin@2026", 12);
  const admin = await prisma.usuario.upsert({
    where: { email: "admin@ztrix.com.br" }, update: {},
    create: { nome: "Administrador", email: "admin@ztrix.com.br", senha_hash: senhaHash, ativo: true, email_verificado: true, primeiro_acesso: false },
  });
  await prisma.usuarioUnidade.upsert({
    where: { id_usuario_unidade: "admin-sede-001" }, update: {},
    create: { id_usuario_unidade: "admin-sede-001", id_usuario: admin.id_usuario, id_unidade: unidade.id_unidade, role: "ADMIN" },
  });
  console.log("âœ… admin@ztrix.com.br / Admin@2026");
}
main().then(() => prisma.$disconnect()).catch((e) => { console.error(e); process.exit(1); });

