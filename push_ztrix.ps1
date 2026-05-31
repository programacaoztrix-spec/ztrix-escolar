cd C:\ztrix-escolar
git config user.email "programacaoztrix@gmail.com"
git config user.name "Ztrix"
@'
.env
.env.local
node_modules/
.next/
*.log

'@ | Set-Content -Path ".gitignore" -Encoding UTF8
@'
/** @type {import(''next'').NextConfig} */
const nextConfig = {}
module.exports = nextConfig

'@ | Set-Content -Path "next.config.js" -Encoding UTF8
@'
{
  "name": "ztrix-escolar",
  "version": "1.0.0",
  "private": true,
  "scripts": {
    "dev": "next dev",
    "build": "prisma generate && next build",
    "start": "next start",
    "postinstall": "prisma generate"
  },
  "dependencies": {
    "next": "14.2.35",
    "react": "^18.3.0",
    "react-dom": "^18.3.0",
    "@prisma/client": "5.22.0",
    "prisma": "5.22.0",
    "next-auth": "^4.24.0",
    "bcryptjs": "^2.4.3",
    "lucide-react": "^0.400.0",
    "clsx": "^2.1.0",
    "tailwind-merge": "^2.4.0"
  },
  "devDependencies": {
    "typescript": "^5.5.0",
    "@types/node": "^20.14.0",
    "@types/react": "^18.3.0",
    "@types/react-dom": "^18.3.0",
    "@types/bcryptjs": "^2.4.0",
    "tailwindcss": "^3.4.0",
    "autoprefixer": "^10.4.0",
    "postcss": "^8.4.0",
    "eslint": "^8.57.0",
    "eslint-config-next": "14.2.35"
  }
}

'@ | Set-Content -Path "package.json" -Encoding UTF8
@'
module.exports = { plugins: { tailwindcss: {}, autoprefixer: {} } }

'@ | Set-Content -Path "postcss.config.js" -Encoding UTF8
New-Item -ItemType Directory -Force -Path "prisma" | Out-Null
@'
// =============================================================================
// SCHEMA PRISMA — SISTEMA DE GESTÃO ESCOLAR v3
// 16 Módulos | ~56 Tabelas | ~620 Campos
// Stack: Next.js + TypeScript + PostgreSQL 17+ + Prisma ORM
// Convenção: todos os PKs e FKs incluem o nome da tabela (id_escola, id_aluno...)
// Charset: UTF-8 | Row Level Security habilitado no PostgreSQL
// =============================================================================

generator client {
  provider = "prisma-client-js"
}

datasource db {
  provider = "postgresql"
  url      = env("DATABASE_URL")
}

// =============================================================================
// ENUMS
// =============================================================================

enum Role {
  ADMIN
  COORDENADOR
  SECRETARIA
  PROFESSOR
  ALUNO
  RESPONSAVEL
}

enum Turno {
  MATUTINO
  VESPERTINO
  NOTURNO
  INTEGRAL
}

enum Segmento {
  INFANTIL
  FUNDAMENTAL_I
  FUNDAMENTAL_II
  MEDIO
  TECNICO
  EJA
}

enum Sexo {
  MASCULINO
  FEMININO
  NAO_INFORMADO
}

enum EstadoCivil {
  SOLTEIRO
  CASADO
  DIVORCIADO
  VIUVO
  OUTRO
}

enum TipoLogradouro {
  RUA
  AVENIDA
  TRAVESSA
  ALAMEDA
  OUTROS
}

enum StatusAluno {
  ATIVO
  INATIVO
  TRANSFERIDO
  FORMADO
}

enum StatusMatricula {
  ATIVA
  TRANCADA
  CANCELADA
  CONCLUIDA
  TRANSFERIDA
}

enum TipoFalta {
  INJUSTIFICADA
  JUSTIFICADA
  ABONO
}

enum TipoAvaliacao {
  PROVA
  TRABALHO
  SEMINARIO
  PARTICIPACAO
  RECUPERACAO
  OUTROS
}

enum StatusPagamento {
  PENDENTE
  PAGO
  ATRASADO
  CANCELADO
  ISENTO
}

enum TipoDesconto {
  BOLSA_PARCIAL
  BOLSA_INTEGRAL
  CONVENIO
  IRMAO
  FUNCIONARIO
  OUTROS
}

enum StatusComunicado {
  RASCUNHO
  PUBLICADO
  ARQUIVADO
}

enum TipoAcervo {
  LIVRO
  REVISTA
  DVD
  MAPA
  PERIODICO
  OUTROS
}

enum EstadoExemplar {
  DISPONIVEL
  EMPRESTADO
  RESERVADO
  DANIFICADO
  EXTRAVIADO
}

enum CondicaoExemplar {
  OTIMO
  BOM
  REGULAR
  RUIM
}

enum StatusEmprestimo {
  ATIVO
  DEVOLVIDO
  ATRASADO
  EXTRAVIADO
}

enum StatusReserva {
  AGUARDANDO
  DISPONIVEL
  RETIRADO
  CANCELADO
  EXPIRADO
}

enum TipoMovEstoque {
  ENTRADA
  SAIDA
  AJUSTE
  DEVOLUCAO
  DESCARTE
}

enum TipoPessoa {
  PJ
  PF
}

enum StatusContaPagar {
  PENDENTE
  PAGO
  VENCIDO
  CANCELADO
  PARCELADO
}

enum TipoFluxoCaixa {
  RECEITA
  DESPESA
}

enum StatusNFSe {
  RASCUNHO
  ENVIANDO
  AUTORIZADA
  CANCELADA
  ERRO
}

enum AmbienteNFSe {
  HOMOLOGACAO
  PRODUCAO
}

enum CanalNotificacao {
  PUSH
  EMAIL
  SMS
  WHATSAPP
  IN_APP
}

enum StatusNotificacao {
  PENDENTE
  ENVIADO
  ENTREGUE
  LIDO
  FALHOU
}

enum PlataformaPush {
  ANDROID
  IOS
  WEB
}

enum TipoRegistroPortaria {
  ENTRADA
  SAIDA
}

enum MotivoSaida {
  NORMAL
  ANTECIPADA
  CONSULTA
  OUTRO
}

enum FormaRegistroPortaria {
  MANUAL
  CATRACA
  QR_CODE
  BIOMETRIA
  FACIAL
}

enum TipoFeriado {
  NACIONAL
  ESTADUAL
  MUNICIPAL
  ESCOLAR
}

// =============================================================================
// MÓDULO 1 — CONFIGURAÇÃO DA ESCOLA / MULTI-UNIDADE
// =============================================================================

model Escola {
  id_escola      String    @id @default(cuid())
  nome           String    @db.VarChar(200)
  cnpj           String?   @unique @db.Char(14)
  inep           String?   @unique @db.VarChar(20)
  email          String?   @db.VarChar(255)
  telefone       String?   @db.VarChar(20)
  site           String?   @db.VarChar(255)
  logo_url       String?
  criado_em      DateTime  @default(now())
  atualizado_em  DateTime  @updatedAt

  unidades       Unidade[]

  @@map("escolas")
}

model Unidade {
  id_unidade     String    @id @default(cuid())
  id_escola      String
  nome           String    @db.VarChar(200)
  codigo         String?   @db.VarChar(20)
  email          String?   @db.VarChar(255)
  telefone       String?   @db.VarChar(20)
  criado_em      DateTime  @default(now())
  atualizado_em  DateTime  @updatedAt

  escola                   Escola                @relation(fields: [id_escola], references: [id_escola])
  endereco_unidade         EnderecoUnidade?
  anos_letivos             AnoLetivo[]
  turmas                   Turma[]
  salas                    Sala[]
  usuario_unidades         UsuarioUnidade[]
  comunicados              Comunicado[]
  agenda                   Agenda[]
  planos_financeiros       PlanoFinanceiro[]
  config_biblioteca        ConfigBiblioteca?
  registros_portaria       RegistroPortaria[]
  visitantes               Visitante[]
  categorias_produto       CategoriaProduto[]
  produtos                 Produto[]
  fornecedores             Fornecedor[]
  centros_custo            CentroCusto[]
  contas_pagar             ContaPagar[]
  fluxo_caixa              FluxoCaixa[]
  config_nfse              ConfigNFSe?
  notas_fiscais            NotaFiscal[]
  notificacoes             Notificacao[]
  acervo                   Acervo[]

  @@map("unidades")
}

model EnderecoUnidade {
  id_endereco_unidade String          @id @default(cuid())
  id_unidade          String          @unique
  tipo_logradouro     TipoLogradouro  @default(RUA)
  logradouro          String          @db.VarChar(255)
  numero              String          @db.VarChar(10)
  complemento         String?         @db.VarChar(100)
  bairro              String          @db.VarChar(100)
  cidade              String          @db.VarChar(100)
  estado              String          @db.Char(2)
  cep                 String          @db.Char(8)
  latitude            Decimal?        @db.Decimal(10, 7)
  longitude           Decimal?        @db.Decimal(10, 7)
  criado_em           DateTime        @default(now())
  atualizado_em       DateTime        @updatedAt

  unidade             Unidade         @relation(fields: [id_unidade], references: [id_unidade])

  @@map("enderecos_unidades")
}

model AnoLetivo {
  id_ano_letivo  String    @id @default(cuid())
  id_unidade     String
  ano            Int
  data_inicio    DateTime  @db.Date
  data_fim       DateTime  @db.Date
  ativo          Boolean   @default(true)
  criado_em      DateTime  @default(now())
  atualizado_em  DateTime  @updatedAt

  unidade        Unidade   @relation(fields: [id_unidade], references: [id_unidade])
  periodos       Periodo[]
  turmas         Turma[]
  matriculas     Matricula[]
  feriados       Feriado[]
  planos_financeiros PlanoFinanceiro[]

  @@unique([id_unidade, ano])
  @@map("anos_letivos")
}

model Periodo {
  id_periodo     String    @id @default(cuid())
  id_ano_letivo  String
  nome           String    @db.VarChar(50)
  ordem          Int
  data_inicio    DateTime  @db.Date
  data_fim       DateTime  @db.Date
  criado_em      DateTime  @default(now())
  atualizado_em  DateTime  @updatedAt

  ano_letivo     AnoLetivo     @relation(fields: [id_ano_letivo], references: [id_ano_letivo])
  avaliacoes     Avaliacao[]
  medias_periodos MediaPeriodo[]

  @@map("periodos")
}

model Feriado {
  id_feriado     String      @id @default(cuid())
  id_ano_letivo  String
  nome           String      @db.VarChar(100)
  data           DateTime    @db.Date
  tipo           TipoFeriado @default(NACIONAL)
  criado_em      DateTime    @default(now())

  ano_letivo     AnoLetivo   @relation(fields: [id_ano_letivo], references: [id_ano_letivo])

  @@map("feriados")
}

model Sala {
  id_sala        String    @id @default(cuid())
  id_unidade     String
  nome           String    @db.VarChar(50)
  capacidade     Int?
  recursos       String[]
  ativo          Boolean   @default(true)
  criado_em      DateTime  @default(now())
  atualizado_em  DateTime  @updatedAt

  unidade        Unidade   @relation(fields: [id_unidade], references: [id_unidade])
  turmas         Turma[]
  horarios       Horario[]

  @@map("salas")
}

// =============================================================================
// MÓDULO 2 — USUÁRIOS E PERMISSÕES (RBAC)
// =============================================================================

model Usuario {
  id_usuario              String      @id @default(cuid())
  // Dados pessoais
  nome                    String      @db.VarChar(200)
  nome_social             String?     @db.VarChar(200)
  data_nascimento         DateTime?   @db.Date
  sexo                    Sexo?       @default(NAO_INFORMADO)
  estado_civil            EstadoCivil?
  naturalidade            String?     @db.VarChar(100)
  nacionalidade           String?     @default("Brasileira") @db.VarChar(50)
  foto_url                String?
  // Documentos
  cpf                     String?     @unique @db.Char(11)
  rg                      String?     @db.VarChar(20)
  rg_orgao_emissor        String?     @db.VarChar(20)
  rg_data_emissao         DateTime?   @db.Date
  cnh                     String?     @db.VarChar(20)
  cnh_categoria           String?     @db.VarChar(5)
  cnh_validade            DateTime?   @db.Date
  passaporte              String?     @db.VarChar(20)
  passaporte_validade     DateTime?   @db.Date
  titulo_eleitor          String?     @db.VarChar(20)
  numero_pis_pasep        String?     @db.VarChar(20)
  ctps                    String?     @db.VarChar(20)
  ctps_serie              String?     @db.VarChar(10)
  numero_registro         String?     @db.VarChar(50)
  orgao_registro          String?     @db.VarChar(50)
  // Endereço
  tipo_logradouro         TipoLogradouro?
  logradouro              String?     @db.VarChar(255)
  numero_endereco         String?     @db.VarChar(10)
  complemento             String?     @db.VarChar(100)
  bairro                  String?     @db.VarChar(100)
  cidade                  String?     @db.VarChar(100)
  estado                  String?     @db.Char(2)
  cep                     String?     @db.Char(8)
  // Contatos
  email                   String      @unique @db.VarChar(255)
  email_secundario        String?     @db.VarChar(255)
  telefone_fixo           String?     @db.VarChar(20)
  telefone_comercial      String?     @db.VarChar(20)
  celular                 String?     @db.VarChar(20)
  celular_secundario      String?     @db.VarChar(20)
  whatsapp                String?     @db.VarChar(20)
  telegram                String?     @db.VarChar(50)
  // Acesso
  senha_hash              String
  ativo                   Boolean     @default(true)
  email_verificado        Boolean     @default(false)
  primeiro_acesso         Boolean     @default(true)
  ultimo_login            DateTime?
  token_reset_senha       String?
  token_reset_expira      DateTime?
  // Auditoria
  criado_em               DateTime    @default(now())
  atualizado_em           DateTime    @updatedAt

  usuario_unidades        UsuarioUnidade[]
  professor               Professor?
  aluno                   Aluno?
  responsavel             Responsavel?
  sessoes                 Sessao[]
  logs_auditoria          LogAuditoria[]
  comunicados_enviados    ComunicadoDestinatario[]
  emprestimos_tomados     Emprestimo[]            @relation("UsuarioEmprestimo")
  emprestimos_atendidos   Emprestimo[]            @relation("AtendenteEmprestimo")
  reservas                Reserva[]
  tokens_push             TokenPush[]
  notificacoes            Notificacao[]
  preferencias_notificacao PreferenciaNotificacao?
  registros_portaria_operador RegistroPortaria[]   @relation("OperadorPortaria")
  visitantes_operador     Visitante[]
  movimentacoes_estoque   MovimentacaoEstoque[]
  contas_pagar_lancadas   ContaPagar[]
  notas_fiscais_tomador   NotaFiscal[]

  @@map("usuarios")
}

model UsuarioUnidade {
  id_usuario_unidade String    @id @default(cuid())
  id_usuario         String
  id_unidade         String
  role               Role
  criado_em          DateTime  @default(now())

  usuario            Usuario   @relation(fields: [id_usuario], references: [id_usuario])
  unidade            Unidade   @relation(fields: [id_unidade], references: [id_unidade])

  @@unique([id_usuario, id_unidade, role])
  @@map("usuario_unidades")
}

model Sessao {
  id_sessao    String    @id @default(cuid())
  id_usuario   String
  token        String    @unique
  ip_origem    String?   @db.VarChar(45)
  user_agent   String?
  dispositivo  String?   @db.VarChar(100)
  expira_em    DateTime
  criado_em    DateTime  @default(now())

  usuario      Usuario   @relation(fields: [id_usuario], references: [id_usuario])

  @@map("sessoes")
}

model LogAuditoria {
  id_log         String    @id @default(cuid())
  id_usuario     String
  acao           String    @db.VarChar(20)
  entidade       String    @db.VarChar(50)
  id_entidade    String    @db.VarChar(30)
  dados_antigos  Json?
  dados_novos    Json?
  ip             String?   @db.VarChar(45)
  criado_em      DateTime  @default(now())

  usuario        Usuario   @relation(fields: [id_usuario], references: [id_usuario])

  @@index([entidade, id_entidade])
  @@index([id_usuario])
  @@index([criado_em])
  @@map("logs_auditoria")
}

// =============================================================================
// MÓDULO 3 — PESSOAS
// =============================================================================

model Aluno {
  id_aluno       String      @id @default(cuid())
  id_usuario     String      @unique
  ra             String?     @unique @db.VarChar(20)
  status         StatusAluno @default(ATIVO)
  observacoes    String?
  criado_em      DateTime    @default(now())
  atualizado_em  DateTime    @updatedAt

  usuario                Usuario            @relation(fields: [id_usuario], references: [id_usuario])
  aluno_responsaveis     AlunoResponsavel[]
  matriculas             Matricula[]
  documentos             Documento[]
  necessidades_especiais NecessidadeEspecial[]
  registros_frequencia   RegistroFrequencia[]
  notas                  Nota[]
  medias_periodos        MediaPeriodo[]
  resultados_finais      ResultadoFinal[]
  registros_portaria     RegistroPortaria[]
  autorizacoes_busca     AutorizacaoBusca[]

  @@map("alunos")
}

model NecessidadeEspecial {
  id_necessidade String    @id @default(cuid())
  id_aluno       String
  tipo           String    @db.VarChar(50)
  descricao      String?
  laudo          String?
  criado_em      DateTime  @default(now())

  aluno          Aluno     @relation(fields: [id_aluno], references: [id_aluno])

  @@map("necessidades_especiais")
}

model Responsavel {
  id_responsavel String    @id @default(cuid())
  id_usuario     String    @unique
  profissao      String?   @db.VarChar(100)
  empresa        String?   @db.VarChar(150)
  criado_em      DateTime  @default(now())
  atualizado_em  DateTime  @updatedAt

  usuario            Usuario            @relation(fields: [id_usuario], references: [id_usuario])
  aluno_responsaveis AlunoResponsavel[]
  registros_portaria RegistroPortaria[]
  autorizacoes_busca AutorizacaoBusca[]

  @@map("responsaveis")
}

model AlunoResponsavel {
  id_aluno_responsavel   String      @id @default(cuid())
  id_aluno               String
  id_responsavel         String
  parentesco             String      @db.VarChar(50)
  responsavel_financeiro Boolean     @default(false)
  responsavel_pedagogico Boolean     @default(true)
  autorizado_buscar      Boolean     @default(false)
  criado_em              DateTime    @default(now())

  aluno                  Aluno       @relation(fields: [id_aluno], references: [id_aluno])
  responsavel            Responsavel @relation(fields: [id_responsavel], references: [id_responsavel])

  @@unique([id_aluno, id_responsavel])
  @@map("aluno_responsaveis")
}

model Professor {
  id_professor    String    @id @default(cuid())
  id_usuario      String    @unique
  formacao        String?
  especializacao  String?
  criado_em       DateTime  @default(now())
  atualizado_em   DateTime  @updatedAt

  usuario                      Usuario                     @relation(fields: [id_usuario], references: [id_usuario])
  professor_disciplinas        ProfessorDisciplina[]
  turma_disciplina_professores TurmaDisciplinaProfessor[]
  horarios                     Horario[]

  @@map("professores")
}

model Documento {
  id_documento  String    @id @default(cuid())
  id_aluno      String
  tipo          String    @db.VarChar(50)
  nome          String    @db.VarChar(200)
  url           String
  verificado    Boolean   @default(false)
  criado_em     DateTime  @default(now())

  aluno         Aluno     @relation(fields: [id_aluno], references: [id_aluno])

  @@map("documentos")
}

// =============================================================================
// MÓDULO 4 — ESTRUTURA CURRICULAR
// =============================================================================

model Disciplina {
  id_disciplina  String    @id @default(cuid())
  nome           String    @db.VarChar(150)
  codigo         String?   @unique @db.VarChar(20)
  carga_horaria  Int
  segmento       Segmento
  obrigatoria    Boolean   @default(true)
  ativo          Boolean   @default(true)
  criado_em      DateTime  @default(now())
  atualizado_em  DateTime  @updatedAt

  professor_disciplinas        ProfessorDisciplina[]
  turma_disciplina_professores TurmaDisciplinaProfessor[]
  horarios                     Horario[]
  medias_periodos              MediaPeriodo[]
  resultados_finais            ResultadoFinal[]

  @@map("disciplinas")
}

model ProfessorDisciplina {
  id_professor_disciplina String     @id @default(cuid())
  id_professor            String
  id_disciplina           String
  criado_em               DateTime   @default(now())

  professor               Professor  @relation(fields: [id_professor], references: [id_professor])
  disciplina              Disciplina @relation(fields: [id_disciplina], references: [id_disciplina])

  @@unique([id_professor, id_disciplina])
  @@map("professor_disciplinas")
}

model Turma {
  id_turma       String    @id @default(cuid())
  id_unidade     String
  id_ano_letivo  String
  id_sala        String?
  nome           String    @db.VarChar(20)
  serie          String    @db.VarChar(50)
  segmento       Segmento
  turno          Turno
  vagas          Int       @default(40)
  ativo          Boolean   @default(true)
  criado_em      DateTime  @default(now())
  atualizado_em  DateTime  @updatedAt

  unidade                      Unidade                     @relation(fields: [id_unidade], references: [id_unidade])
  ano_letivo                   AnoLetivo                   @relation(fields: [id_ano_letivo], references: [id_ano_letivo])
  sala                         Sala?                       @relation(fields: [id_sala], references: [id_sala])
  matriculas                   Matricula[]
  turma_disciplina_professores TurmaDisciplinaProfessor[]
  horarios                     Horario[]
  resultados_finais            ResultadoFinal[]
  agenda                       Agenda[]

  @@map("turmas")
}

model TurmaDisciplinaProfessor {
  id_turma_disciplina_professor String     @id @default(cuid())
  id_turma                      String
  id_disciplina                 String
  id_professor                  String
  aulas_semana                  Int        @default(2)
  criado_em                     DateTime   @default(now())
  atualizado_em                 DateTime   @updatedAt

  turma                         Turma      @relation(fields: [id_turma], references: [id_turma])
  disciplina                    Disciplina @relation(fields: [id_disciplina], references: [id_disciplina])
  professor                     Professor  @relation(fields: [id_professor], references: [id_professor])
  frequencias                   Frequencia[]
  avaliacoes                    Avaliacao[]

  @@unique([id_turma, id_disciplina, id_professor])
  @@map("turma_disciplina_professores")
}

// =============================================================================
// MÓDULO 5 — MATRÍCULA
// =============================================================================

model Matricula {
  id_matricula          String          @id @default(cuid())
  id_aluno              String
  id_turma              String
  id_ano_letivo         String
  numero_matricula      String?         @unique @db.VarChar(30)
  status                StatusMatricula @default(ATIVA)
  data_matricula        DateTime        @default(now())
  data_cancelamento     DateTime?       @db.Date
  motivo_cancelamento   String?
  observacoes           String?
  criado_em             DateTime        @default(now())
  atualizado_em         DateTime        @updatedAt

  aluno                 Aluno           @relation(fields: [id_aluno], references: [id_aluno])
  turma                 Turma           @relation(fields: [id_turma], references: [id_turma])
  ano_letivo            AnoLetivo       @relation(fields: [id_ano_letivo], references: [id_ano_letivo])
  mensalidades          Mensalidade[]
  notas_fiscais         NotaFiscal[]

  @@unique([id_aluno, id_turma, id_ano_letivo])
  @@map("matriculas")
}

// =============================================================================
// MÓDULO 6 — GRADE HORÁRIA
// =============================================================================

model Horario {
  id_horario     String    @id @default(cuid())
  id_turma       String
  id_disciplina  String
  id_professor   String
  id_sala        String?
  dia_semana     Int
  hora_inicio    String    @db.VarChar(5)
  hora_fim       String    @db.VarChar(5)
  criado_em      DateTime  @default(now())
  atualizado_em  DateTime  @updatedAt

  turma          Turma      @relation(fields: [id_turma], references: [id_turma])
  disciplina     Disciplina @relation(fields: [id_disciplina], references: [id_disciplina])
  professor      Professor  @relation(fields: [id_professor], references: [id_professor])
  sala           Sala?      @relation(fields: [id_sala], references: [id_sala])

  @@map("horarios")
}

// =============================================================================
// MÓDULO 7 — FREQUÊNCIA
// =============================================================================

model Frequencia {
  id_frequencia                 String    @id @default(cuid())
  id_turma_disciplina_professor String
  data                          DateTime  @db.Date
  conteudo                      String?
  criado_em                     DateTime  @default(now())
  atualizado_em                 DateTime  @updatedAt

  turma_disciplina_professor    TurmaDisciplinaProfessor @relation(fields: [id_turma_disciplina_professor], references: [id_turma_disciplina_professor])
  registros_frequencia          RegistroFrequencia[]

  @@unique([id_turma_disciplina_professor, data])
  @@index([data])
  @@map("frequencias")
}

model RegistroFrequencia {
  id_registro_frequencia String      @id @default(cuid())
  id_frequencia          String
  id_aluno               String
  presente               Boolean     @default(true)
  tipo_falta             TipoFalta?
  justificativa          String?
  criado_em              DateTime    @default(now())
  atualizado_em          DateTime    @updatedAt

  frequencia             Frequencia  @relation(fields: [id_frequencia], references: [id_frequencia])
  aluno                  Aluno       @relation(fields: [id_aluno], references: [id_aluno])

  @@unique([id_frequencia, id_aluno])
  @@index([id_aluno])
  @@map("registros_frequencia")
}

// =============================================================================
// MÓDULO 8 — AVALIAÇÕES E NOTAS
// =============================================================================

model Avaliacao {
  id_avaliacao                  String        @id @default(cuid())
  id_turma_disciplina_professor String
  id_periodo                    String
  titulo                        String        @db.VarChar(200)
  tipo                          TipoAvaliacao @default(PROVA)
  peso                          Decimal       @default(1.0) @db.Decimal(4, 2)
  nota_maxima                   Decimal       @default(10.0) @db.Decimal(5, 2)
  data                          DateTime?     @db.Date
  descricao                     String?
  criado_em                     DateTime      @default(now())
  atualizado_em                 DateTime      @updatedAt

  turma_disciplina_professor    TurmaDisciplinaProfessor @relation(fields: [id_turma_disciplina_professor], references: [id_turma_disciplina_professor])
  periodo                       Periodo       @relation(fields: [id_periodo], references: [id_periodo])
  notas                         Nota[]

  @@map("avaliacoes")
}

model Nota {
  id_nota        String    @id @default(cuid())
  id_avaliacao   String
  id_aluno       String
  valor          Decimal?  @db.Decimal(5, 2)
  recuperacao    Decimal?  @db.Decimal(5, 2)
  observacao     String?
  criado_em      DateTime  @default(now())
  atualizado_em  DateTime  @updatedAt

  avaliacao      Avaliacao @relation(fields: [id_avaliacao], references: [id_avaliacao])
  aluno          Aluno     @relation(fields: [id_aluno], references: [id_aluno])

  @@unique([id_avaliacao, id_aluno])
  @@index([id_aluno])
  @@map("notas")
}

model MediaPeriodo {
  id_media_periodo      String     @id @default(cuid())
  id_aluno              String
  id_periodo            String
  id_disciplina         String
  media                 Decimal    @db.Decimal(5, 2)
  percentual_frequencia Decimal    @db.Decimal(5, 2)
  situacao              String     @db.VarChar(20)
  calculado_em          DateTime   @default(now())

  aluno                 Aluno      @relation(fields: [id_aluno], references: [id_aluno])
  periodo               Periodo    @relation(fields: [id_periodo], references: [id_periodo])
  disciplina            Disciplina @relation(fields: [id_disciplina], references: [id_disciplina])

  @@unique([id_aluno, id_periodo, id_disciplina])
  @@map("medias_periodos")
}

model ResultadoFinal {
  id_resultado_final    String     @id @default(cuid())
  id_aluno              String
  id_turma              String
  id_ano_letivo         String
  id_disciplina         String
  media_final           Decimal    @db.Decimal(5, 2)
  percentual_frequencia Decimal    @db.Decimal(5, 2)
  situacao              String     @db.VarChar(20)
  deliberacao           String?    @db.VarChar(30)
  criado_em             DateTime   @default(now())
  atualizado_em         DateTime   @updatedAt

  aluno                 Aluno      @relation(fields: [id_aluno], references: [id_aluno])
  turma                 Turma      @relation(fields: [id_turma], references: [id_turma])
  ano_letivo            AnoLetivo  @relation(fields: [id_ano_letivo], references: [id_ano_letivo])
  disciplina            Disciplina @relation(fields: [id_disciplina], references: [id_disciplina])

  @@unique([id_aluno, id_turma, id_ano_letivo, id_disciplina])
  @@map("resultados_finais")
}

// =============================================================================
// MÓDULO 9 — FINANCEIRO (RECEITAS)
// =============================================================================

model PlanoFinanceiro {
  id_plano_financeiro String    @id @default(cuid())
  id_unidade          String
  id_ano_letivo       String
  nome                String    @db.VarChar(100)
  valor_mensalidade   Decimal   @db.Decimal(10, 2)
  dia_vencimento      Int       @default(10)
  total_parcelas      Int       @default(12)
  ativo               Boolean   @default(true)
  criado_em           DateTime  @default(now())
  atualizado_em       DateTime  @updatedAt

  unidade             Unidade   @relation(fields: [id_unidade], references: [id_unidade])
  ano_letivo          AnoLetivo @relation(fields: [id_ano_letivo], references: [id_ano_letivo])
  mensalidades        Mensalidade[]

  @@map("planos_financeiros")
}

model Mensalidade {
  id_mensalidade   String          @id @default(cuid())
  id_matricula     String
  id_plano         String?
  numero_parcela   Int
  valor_original   Decimal         @db.Decimal(10, 2)
  valor_desconto   Decimal         @default(0) @db.Decimal(10, 2)
  valor_final      Decimal         @db.Decimal(10, 2)
  tipo_desconto    TipoDesconto?
  data_vencimento  DateTime        @db.Date
  data_pagamento   DateTime?       @db.Date
  status           StatusPagamento @default(PENDENTE)
  comprovante      String?
  observacao       String?
  criado_em        DateTime        @default(now())
  atualizado_em    DateTime        @updatedAt

  matricula        Matricula       @relation(fields: [id_matricula], references: [id_matricula])
  plano            PlanoFinanceiro? @relation(fields: [id_plano], references: [id_plano_financeiro])
  notas_fiscais    NotaFiscal[]
  fluxo_caixa      FluxoCaixa[]

  @@index([data_vencimento])
  @@index([status])
  @@map("mensalidades")
}

// =============================================================================
// MÓDULO 10 — COMUNICAÇÃO
// =============================================================================

model Comunicado {
  id_comunicado  String           @id @default(cuid())
  id_autor       String
  id_unidade     String
  titulo         String           @db.VarChar(255)
  conteudo       String
  fixado         Boolean          @default(false)
  status         StatusComunicado @default(RASCUNHO)
  publicado_em   DateTime?
  criado_em      DateTime         @default(now())
  atualizado_em  DateTime         @updatedAt

  unidade        Unidade          @relation(fields: [id_unidade], references: [id_unidade])
  destinatarios  ComunicadoDestinatario[]
  anexos         ComunicadoAnexo[]

  @@map("comunicados")
}

model ComunicadoDestinatario {
  id_comunicado_destinatario String     @id @default(cuid())
  id_comunicado              String
  id_usuario                 String
  lido                       Boolean    @default(false)
  lido_em                    DateTime?
  criado_em                  DateTime   @default(now())

  comunicado                 Comunicado @relation(fields: [id_comunicado], references: [id_comunicado])
  usuario                    Usuario    @relation(fields: [id_usuario], references: [id_usuario])

  @@unique([id_comunicado, id_usuario])
  @@map("comunicado_destinatarios")
}

model ComunicadoAnexo {
  id_comunicado_anexo String     @id @default(cuid())
  id_comunicado       String
  nome                String     @db.VarChar(200)
  url                 String
  tamanho             Int
  criado_em           DateTime   @default(now())

  comunicado          Comunicado @relation(fields: [id_comunicado], references: [id_comunicado])

  @@map("comunicado_anexos")
}

model Agenda {
  id_agenda      String    @id @default(cuid())
  id_unidade     String
  id_turma       String?
  titulo         String    @db.VarChar(255)
  descricao      String?
  data_inicio    DateTime
  data_fim       DateTime?
  tipo           String    @db.VarChar(30)
  criado_em      DateTime  @default(now())
  atualizado_em  DateTime  @updatedAt

  unidade        Unidade   @relation(fields: [id_unidade], references: [id_unidade])
  turma          Turma?    @relation(fields: [id_turma], references: [id_turma])

  @@index([data_inicio])
  @@map("agenda")
}

// =============================================================================
// MÓDULO 11 — BIBLIOTECA
// =============================================================================

model Acervo {
  id_acervo         String     @id @default(cuid())
  id_unidade        String
  tipo              TipoAcervo @default(LIVRO)
  titulo            String     @db.VarChar(300)
  autor             String?    @db.VarChar(300)
  editora           String?    @db.VarChar(150)
  isbn              String?    @unique @db.VarChar(20)
  edicao            String?    @db.VarChar(20)
  ano_publicacao    Int?
  idioma            String?    @default("Português") @db.VarChar(30)
  assunto           String?    @db.VarChar(200)
  localizacao       String?    @db.VarChar(50)
  total_exemplares  Int        @default(1)
  exemplares_disp   Int        @default(1)
  capa_url          String?
  descricao         String?
  ativo             Boolean    @default(true)
  criado_em         DateTime   @default(now())
  atualizado_em     DateTime   @updatedAt

  unidade           Unidade    @relation(fields: [id_unidade], references: [id_unidade])
  exemplares        Exemplar[]
  reservas          Reserva[]

  @@map("acervo")
}

model Exemplar {
  id_exemplar        String           @id @default(cuid())
  id_acervo          String
  codigo_tombamento  String           @unique @db.VarChar(50)
  estado             EstadoExemplar   @default(DISPONIVEL)
  condicao           CondicaoExemplar @default(BOM)
  data_aquisicao     DateTime?        @db.Date
  valor_aquisicao    Decimal?         @db.Decimal(10, 2)
  observacoes        String?
  criado_em          DateTime         @default(now())
  atualizado_em      DateTime         @updatedAt

  acervo             Acervo           @relation(fields: [id_acervo], references: [id_acervo])
  emprestimos        Emprestimo[]

  @@map("exemplares")
}

model Emprestimo {
  id_emprestimo      String           @id @default(cuid())
  id_exemplar        String
  id_usuario         String
  id_atendente       String
  data_emprestimo    DateTime         @default(now())
  data_prev_devol    DateTime         @db.Date
  data_devolucao     DateTime?
  status             StatusEmprestimo @default(ATIVO)
  multa_valor        Decimal?         @db.Decimal(8, 2)
  multa_paga         Boolean          @default(false)
  observacoes        String?
  criado_em          DateTime         @default(now())
  atualizado_em      DateTime         @updatedAt

  exemplar           Exemplar         @relation(fields: [id_exemplar], references: [id_exemplar])
  usuario            Usuario          @relation("UsuarioEmprestimo", fields: [id_usuario], references: [id_usuario])
  atendente          Usuario          @relation("AtendenteEmprestimo", fields: [id_atendente], references: [id_usuario])

  @@index([status])
  @@index([data_prev_devol])
  @@map("emprestimos")
}

model Reserva {
  id_reserva      String        @id @default(cuid())
  id_acervo       String
  id_usuario      String
  data_reserva    DateTime      @default(now())
  data_expiracao  DateTime
  status          StatusReserva @default(AGUARDANDO)
  criado_em       DateTime      @default(now())
  atualizado_em   DateTime      @updatedAt

  acervo          Acervo        @relation(fields: [id_acervo], references: [id_acervo])
  usuario         Usuario       @relation(fields: [id_usuario], references: [id_usuario])

  @@map("reservas")
}

model ConfigBiblioteca {
  id_config_biblioteca String    @id @default(cuid())
  id_unidade           String    @unique
  prazo_aluno          Int       @default(7)
  prazo_professor      Int       @default(15)
  max_emprestimos      Int       @default(3)
  multa_dia            Decimal   @default(0.50) @db.Decimal(6, 2)
  renovacao_permitida  Boolean   @default(true)
  max_renovacoes       Int       @default(2)
  criado_em            DateTime  @default(now())
  atualizado_em        DateTime  @updatedAt

  unidade              Unidade   @relation(fields: [id_unidade], references: [id_unidade])

  @@map("config_biblioteca")
}

// =============================================================================
// MÓDULO 12 — PORTARIA E CONTROLE DE ACESSO
// =============================================================================

model RegistroPortaria {
  id_registro_portaria String                @id @default(cuid())
  id_unidade           String
  id_aluno             String
  id_responsavel       String?
  id_operador          String?
  tipo                 TipoRegistroPortaria
  motivo_saida         MotivoSaida?
  forma_registro       FormaRegistroPortaria @default(MANUAL)
  data_hora            DateTime              @default(now())
  observacoes          String?
  criado_em            DateTime              @default(now())

  unidade              Unidade               @relation(fields: [id_unidade], references: [id_unidade])
  aluno                Aluno                 @relation(fields: [id_aluno], references: [id_aluno])
  responsavel          Responsavel?          @relation(fields: [id_responsavel], references: [id_responsavel])
  operador             Usuario?              @relation("OperadorPortaria", fields: [id_operador], references: [id_usuario])

  @@index([id_aluno, data_hora])
  @@map("registros_portaria")
}

model Visitante {
  id_visitante    String    @id @default(cuid())
  id_unidade      String
  id_operador     String?
  nome            String    @db.VarChar(200)
  cpf             String?   @db.Char(11)
  rg              String?   @db.VarChar(20)
  empresa         String?   @db.VarChar(150)
  motivo_visita   String    @db.VarChar(200)
  pessoa_visitada String    @db.VarChar(200)
  setor_destino   String?   @db.VarChar(100)
  foto_url        String?
  cracha_numero   String?   @db.VarChar(20)
  entrada_em      DateTime  @default(now())
  saida_em        DateTime?
  criado_em       DateTime  @default(now())

  unidade         Unidade   @relation(fields: [id_unidade], references: [id_unidade])
  operador        Usuario?  @relation(fields: [id_operador], references: [id_usuario])

  @@index([entrada_em])
  @@map("visitantes")
}

model AutorizacaoBusca {
  id_autorizacao_busca String      @id @default(cuid())
  id_aluno             String
  id_responsavel       String?
  nome                 String      @db.VarChar(200)
  cpf                  String?     @db.Char(11)
  rg                   String?     @db.VarChar(20)
  parentesco           String      @db.VarChar(50)
  telefone             String?     @db.VarChar(20)
  foto_url             String?
  validade             DateTime?   @db.Date
  ativo                Boolean     @default(true)
  criado_em            DateTime    @default(now())
  atualizado_em        DateTime    @updatedAt

  aluno                Aluno       @relation(fields: [id_aluno], references: [id_aluno])
  responsavel          Responsavel? @relation(fields: [id_responsavel], references: [id_responsavel])

  @@map("autorizacoes_busca")
}

// =============================================================================
// MÓDULO 13 — NOTIFICAÇÕES
// =============================================================================

model TokenPush {
  id_token_push  String         @id @default(cuid())
  id_usuario     String
  token          String         @unique
  plataforma     PlataformaPush
  dispositivo    String?        @db.VarChar(100)
  app_versao     String?        @db.VarChar(20)
  ativo          Boolean        @default(true)
  ultimo_uso     DateTime?
  criado_em      DateTime       @default(now())
  atualizado_em  DateTime       @updatedAt

  usuario        Usuario        @relation(fields: [id_usuario], references: [id_usuario])

  @@map("tokens_push")
}

model Notificacao {
  id_notificacao  String            @id @default(cuid())
  id_usuario      String
  id_unidade      String?
  canal           CanalNotificacao
  tipo            String            @db.VarChar(50)
  titulo          String            @db.VarChar(255)
  mensagem        String
  dados_extras    Json?
  status          StatusNotificacao @default(PENDENTE)
  tentativas      Int               @default(0)
  erro            String?
  agendado_para   DateTime?
  enviado_em      DateTime?
  lido_em         DateTime?
  criado_em       DateTime          @default(now())
  atualizado_em   DateTime          @updatedAt

  usuario         Usuario           @relation(fields: [id_usuario], references: [id_usuario])
  unidade         Unidade?          @relation(fields: [id_unidade], references: [id_unidade])

  @@index([status, agendado_para])
  @@index([id_usuario, status])
  @@map("notificacoes")
}

model PreferenciaNotificacao {
  id_preferencia_notif String    @id @default(cuid())
  id_usuario           String    @unique
  nota_lancada_push    Boolean   @default(true)
  nota_lancada_email   Boolean   @default(false)
  falta_push           Boolean   @default(true)
  falta_whatsapp       Boolean   @default(false)
  mensalidade_push     Boolean   @default(true)
  mensalidade_email    Boolean   @default(true)
  comunicado_push      Boolean   @default(true)
  portaria_push        Boolean   @default(true)
  criado_em            DateTime  @default(now())
  atualizado_em        DateTime  @updatedAt

  usuario              Usuario   @relation(fields: [id_usuario], references: [id_usuario])

  @@map("preferencias_notificacao")
}

// =============================================================================
// MÓDULO 14 — ALMOXARIFADO / ESTOQUE
// =============================================================================

model CategoriaProduto {
  id_categoria_produto String    @id @default(cuid())
  id_unidade           String
  nome                 String    @db.VarChar(100)
  descricao            String?
  criado_em            DateTime  @default(now())

  unidade              Unidade   @relation(fields: [id_unidade], references: [id_unidade])
  produtos             Produto[]

  @@map("categorias_produto")
}

model Produto {
  id_produto            String           @id @default(cuid())
  id_unidade            String
  id_categoria_produto  String?
  nome                  String           @db.VarChar(200)
  descricao             String?
  unidade_medida        String           @db.VarChar(20)
  codigo_barras         String?          @unique @db.VarChar(50)
  estoque_atual         Decimal          @default(0) @db.Decimal(10, 3)
  estoque_minimo        Decimal          @default(0) @db.Decimal(10, 3)
  estoque_maximo        Decimal?         @db.Decimal(10, 3)
  valor_unitario        Decimal?         @db.Decimal(10, 2)
  localizacao           String?          @db.VarChar(50)
  ativo                 Boolean          @default(true)
  criado_em             DateTime         @default(now())
  atualizado_em         DateTime         @updatedAt

  unidade               Unidade          @relation(fields: [id_unidade], references: [id_unidade])
  categoria             CategoriaProduto? @relation(fields: [id_categoria_produto], references: [id_categoria_produto])
  movimentacoes         MovimentacaoEstoque[]

  @@map("produtos")
}

model MovimentacaoEstoque {
  id_movimentacao_estoque String         @id @default(cuid())
  id_produto              String
  id_usuario              String
  tipo                    TipoMovEstoque
  quantidade              Decimal        @db.Decimal(10, 3)
  saldo_anterior          Decimal        @db.Decimal(10, 3)
  saldo_posterior         Decimal        @db.Decimal(10, 3)
  valor_unitario          Decimal?       @db.Decimal(10, 2)
  documento_ref           String?        @db.VarChar(50)
  destino                 String?        @db.VarChar(150)
  observacoes             String?
  data_movimentacao       DateTime       @default(now())
  criado_em               DateTime       @default(now())

  produto                 Produto        @relation(fields: [id_produto], references: [id_produto])
  usuario                 Usuario        @relation(fields: [id_usuario], references: [id_usuario])

  @@index([id_produto, data_movimentacao])
  @@map("movimentacoes_estoque")
}

model Fornecedor {
  id_fornecedor   String     @id @default(cuid())
  id_unidade      String
  tipo            TipoPessoa @default(PJ)
  razao_social    String     @db.VarChar(200)
  nome_fantasia   String?    @db.VarChar(200)
  cnpj_cpf        String?    @unique @db.VarChar(18)
  ie              String?    @db.VarChar(20)
  email           String?    @db.VarChar(255)
  telefone        String?    @db.VarChar(20)
  celular         String?    @db.VarChar(20)
  site            String?    @db.VarChar(255)
  logradouro      String?    @db.VarChar(255)
  cidade          String?    @db.VarChar(100)
  estado          String?    @db.Char(2)
  cep             String?    @db.Char(8)
  banco           String?    @db.VarChar(50)
  agencia         String?    @db.VarChar(10)
  conta           String?    @db.VarChar(20)
  tipo_pix        String?    @db.VarChar(20)
  chave_pix       String?    @db.VarChar(100)
  ativo           Boolean    @default(true)
  observacoes     String?
  criado_em       DateTime   @default(now())
  atualizado_em   DateTime   @updatedAt

  unidade         Unidade    @relation(fields: [id_unidade], references: [id_unidade])
  contas_pagar    ContaPagar[]

  @@map("fornecedores")
}

// =============================================================================
// MÓDULO 15 — CONTAS A PAGAR
// =============================================================================

model CentroCusto {
  id_centro_custo String    @id @default(cuid())
  id_unidade      String
  nome            String    @db.VarChar(100)
  codigo          String?   @db.VarChar(20)
  descricao       String?
  ativo           Boolean   @default(true)
  criado_em       DateTime  @default(now())

  unidade         Unidade   @relation(fields: [id_unidade], references: [id_unidade])
  contas_pagar    ContaPagar[]

  @@map("centros_custo")
}

model ContaPagar {
  id_conta_pagar      String           @id @default(cuid())
  id_unidade          String
  id_fornecedor       String?
  id_centro_custo     String?
  id_usuario_lanc     String
  descricao           String           @db.VarChar(255)
  categoria           String           @db.VarChar(50)
  numero_documento    String?          @db.VarChar(50)
  valor_original      Decimal          @db.Decimal(12, 2)
  valor_desconto      Decimal          @default(0) @db.Decimal(12, 2)
  valor_acrescimo     Decimal          @default(0) @db.Decimal(12, 2)
  valor_final         Decimal          @db.Decimal(12, 2)
  data_competencia    DateTime         @db.Date
  data_vencimento     DateTime         @db.Date
  data_pagamento      DateTime?        @db.Date
  forma_pagamento     String?          @db.VarChar(30)
  status              StatusContaPagar @default(PENDENTE)
  comprovante_url     String?
  recorrente          Boolean          @default(false)
  observacoes         String?
  criado_em           DateTime         @default(now())
  atualizado_em       DateTime         @updatedAt

  unidade             Unidade          @relation(fields: [id_unidade], references: [id_unidade])
  fornecedor          Fornecedor?      @relation(fields: [id_fornecedor], references: [id_fornecedor])
  centro_custo        CentroCusto?     @relation(fields: [id_centro_custo], references: [id_centro_custo])
  lancador            Usuario          @relation(fields: [id_usuario_lanc], references: [id_usuario])
  fluxo_caixa         FluxoCaixa[]

  @@index([data_vencimento])
  @@index([status])
  @@map("contas_pagar")
}

model FluxoCaixa {
  id_fluxo_caixa   String         @id @default(cuid())
  id_unidade       String
  id_mensalidade   String?
  id_conta_pagar   String?
  data             DateTime       @db.Date
  tipo             TipoFluxoCaixa
  origem           String         @db.VarChar(50)
  descricao        String         @db.VarChar(255)
  valor            Decimal        @db.Decimal(12, 2)
  saldo_acumulado  Decimal        @db.Decimal(14, 2)
  criado_em        DateTime       @default(now())

  unidade          Unidade        @relation(fields: [id_unidade], references: [id_unidade])
  mensalidade      Mensalidade?   @relation(fields: [id_mensalidade], references: [id_mensalidade])
  conta_pagar      ContaPagar?    @relation(fields: [id_conta_pagar], references: [id_conta_pagar])

  @@index([data])
  @@map("fluxo_caixa")
}

// =============================================================================
// MÓDULO 16 — NOTA FISCAL DE SERVIÇO (NFS-e)
// =============================================================================

model ConfigNFSe {
  id_config_nfse      String       @id @default(cuid())
  id_unidade          String       @unique
  municipio_codigo    String       @db.VarChar(10)
  municipio_nome      String       @db.VarChar(100)
  inscricao_municipal String       @db.VarChar(30)
  regime_tributario   String       @db.VarChar(20)
  codigo_servico      String       @db.VarChar(20)
  aliquota_iss        Decimal      @db.Decimal(5, 4)
  certificado_url     String?
  certificado_senha   String?
  ambiente            AmbienteNFSe @default(HOMOLOGACAO)
  serie_rps           String       @default("1") @db.VarChar(5)
  ultimo_numero_rps   Int          @default(0)
  ativo               Boolean      @default(false)
  criado_em           DateTime     @default(now())
  atualizado_em       DateTime     @updatedAt

  unidade             Unidade      @relation(fields: [id_unidade], references: [id_unidade])
  notas_fiscais       NotaFiscal[]

  @@map("config_nfse")
}

model NotaFiscal {
  id_nota_fiscal     String     @id @default(cuid())
  id_unidade         String
  id_config_nfse     String
  id_matricula       String?
  id_tomador         String
  numero_rps         Int
  numero_nfse        String?    @db.VarChar(30)
  codigo_verificacao String?    @db.VarChar(50)
  data_emissao       DateTime   @default(now())
  data_competencia   DateTime   @db.Date
  descricao_servico  String
  valor_servico      Decimal    @db.Decimal(12, 2)
  valor_desconto     Decimal    @default(0) @db.Decimal(12, 2)
  valor_iss          Decimal    @db.Decimal(12, 2)
  valor_pis          Decimal?   @db.Decimal(12, 2)
  valor_cofins       Decimal?   @db.Decimal(12, 2)
  valor_ir           Decimal?   @db.Decimal(12, 2)
  valor_liquido      Decimal    @db.Decimal(12, 2)
  status             StatusNFSe @default(RASCUNHO)
  xml_rps            String?
  xml_nfse           String?
  url_danfse         String?
  motivo_cancelamento String?
  erro_mensagem      String?
  criado_em          DateTime   @default(now())
  atualizado_em      DateTime   @updatedAt

  unidade            Unidade    @relation(fields: [id_unidade], references: [id_unidade])
  config_nfse        ConfigNFSe @relation(fields: [id_config_nfse], references: [id_config_nfse])
  matricula          Matricula? @relation(fields: [id_matricula], references: [id_matricula])
  tomador            Usuario    @relation(fields: [id_tomador], references: [id_usuario])
  logs_nfse          LogNFSe[]

  @@index([status])
  @@map("notas_fiscais")
}

model LogNFSe {
  id_log_nfse      String     @id @default(cuid())
  id_nota_fiscal   String
  operacao         String     @db.VarChar(50)
  requisicao_xml   String?
  resposta_xml     String?
  status_http      Int?
  sucesso          Boolean
  criado_em        DateTime   @default(now())

  nota_fiscal      NotaFiscal @relation(fields: [id_nota_fiscal], references: [id_nota_fiscal])

  @@map("logs_nfse")
}

'@ | Set-Content -Path "prisma/schema.prisma" -Encoding UTF8
New-Item -ItemType Directory -Force -Path "prisma" | Out-Null
@'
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
  console.log("✅ admin@ztrix.com.br / Admin@2026");
}
main().then(() => prisma.$disconnect()).catch((e) => { console.error(e); process.exit(1); });

'@ | Set-Content -Path "prisma/seed.ts" -Encoding UTF8
New-Item -ItemType Directory -Force -Path "src/app/(auth)/login" | Out-Null
@'
"use client";
import { useState } from "react";
import { signIn } from "next-auth/react";
import { useRouter } from "next/navigation";
export default function LoginPage() {
  const router = useRouter();
  const [email, setEmail] = useState("");
  const [senha, setSenha] = useState("");
  const [erro, setErro] = useState("");
  const [loading, setLoading] = useState(false);
  async function handleLogin(e: React.FormEvent) {
    e.preventDefault(); setLoading(true); setErro("");
    const r = await signIn("credentials", { email, senha, redirect: false });
    if (r?.error) { setErro("E-mail ou senha incorretos."); setLoading(false); } else router.push("/dashboard");
  }
  return (
    <div className="min-h-screen bg-gradient-to-br from-blue-950 to-blue-800 flex items-center justify-center p-4">
      <div className="w-full max-w-md">
        <div className="text-center mb-8">
          <div className="inline-flex items-center justify-center w-16 h-16 bg-white rounded-2xl shadow-lg mb-4">
            <span className="text-blue-900 font-bold text-2xl">Z</span>
          </div>
          <h1 className="text-3xl font-bold text-white">Ztrix Escolar</h1>
          <p className="text-blue-300 mt-1">Sistema de Gestão Escolar</p>
        </div>
        <div className="bg-white rounded-2xl shadow-2xl p-8">
          <h2 className="text-xl font-semibold text-gray-800 mb-6">Acesse sua conta</h2>
          <form onSubmit={handleLogin} className="space-y-4">
            <div>
              <label className="block text-sm font-medium text-gray-700 mb-1">E-mail</label>
              <input type="email" value={email} onChange={e => setEmail(e.target.value)} required placeholder="seu@email.com" className="w-full px-4 py-2.5 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500 outline-none" />
            </div>
            <div>
              <label className="block text-sm font-medium text-gray-700 mb-1">Senha</label>
              <input type="password" value={senha} onChange={e => setSenha(e.target.value)} required placeholder="••••••••" className="w-full px-4 py-2.5 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500 outline-none" />
            </div>
            {erro && <div className="bg-red-50 border border-red-200 text-red-700 px-4 py-3 rounded-lg text-sm">{erro}</div>}
            <button type="submit" disabled={loading} className="w-full bg-blue-900 hover:bg-blue-800 disabled:bg-blue-400 text-white font-medium py-2.5 rounded-lg transition">
              {loading ? "Entrando..." : "Entrar"}
            </button>
          </form>
        </div>
        <p className="text-center text-blue-400 text-xs mt-6">© 2026 Ztrix Escolar</p>
      </div>
    </div>
  );
}

'@ | Set-Content -Path "src/app/(auth)/login/page.tsx" -Encoding UTF8
New-Item -ItemType Directory -Force -Path "src/app/(sistema)/dashboard" | Out-Null
@'
import { getServerSession } from "next-auth";
import { redirect } from "next/navigation";
export default async function DashboardPage() {
  const session = await getServerSession();
  if (!session) redirect("/login");
  const modulos = ["Alunos","Professores","Turmas","Matrículas","Frequência","Notas","Financeiro","Comunicados","Biblioteca","Portaria","Almoxarifado","NFS-e"];
  return (
    <div className="min-h-screen bg-gray-50">
      <div className="bg-white border-b px-6 py-4 flex items-center justify-between shadow-sm">
        <div className="flex items-center gap-3">
          <div className="w-8 h-8 bg-blue-900 rounded-lg flex items-center justify-center"><span className="text-white font-bold text-sm">Z</span></div>
          <h1 className="font-semibold text-gray-800">Ztrix Escolar</h1>
        </div>
        <span className="text-sm text-gray-600">{session.user?.name}</span>
      </div>
      <div className="p-6 max-w-6xl mx-auto">
        <h2 className="text-2xl font-bold text-gray-800 mb-1">Dashboard</h2>
        <p className="text-gray-500 mb-8">Bem-vindo ao Ztrix Escolar!</p>
        <div className="grid grid-cols-2 md:grid-cols-3 lg:grid-cols-4 gap-4">
          {modulos.map(m => (
            <button key={m} className="bg-white border border-gray-200 rounded-xl p-5 text-left hover:border-blue-400 hover:shadow-md transition text-sm font-medium text-gray-700">{m}</button>
          ))}
        </div>
      </div>
    </div>
  );
}

'@ | Set-Content -Path "src/app/(sistema)/dashboard/page.tsx" -Encoding UTF8
New-Item -ItemType Directory -Force -Path "src/app/api/auth/[...nextauth]" | Out-Null
@'
import NextAuth from "next-auth";
import CredentialsProvider from "next-auth/providers/credentials";
import { compare } from "bcryptjs";
import { prisma } from "@/lib/prisma";
const handler = NextAuth({
  session: { strategy: "jwt", maxAge: 86400 },
  pages: { signIn: "/login" },
  providers: [
    CredentialsProvider({
      name: "credentials",
      credentials: { email: { type: "email" }, senha: { type: "password" } },
      async authorize(credentials) {
        if (!credentials?.email || !credentials?.senha) return null;
        const u = await prisma.usuario.findUnique({ where: { email: credentials.email }, include: { usuario_unidades: true } });
        if (!u || !u.ativo) return null;
        if (!(await compare(credentials.senha, u.senha_hash))) return null;
        await prisma.usuario.update({ where: { id_usuario: u.id_usuario }, data: { ultimo_login: new Date() } });
        return { id: u.id_usuario, name: u.nome_social ?? u.nome, email: u.email, papeis: u.usuario_unidades.map(x => ({ role: x.role, id_unidade: x.id_unidade })) };
      },
    }),
  ],
  callbacks: {
    async jwt({ token, user }) { if (user) { token.id_usuario = user.id; token.papeis = (user as any).papeis; } return token; },
    async session({ session, token }) { session.user.id_usuario = token.id_usuario as string; session.user.papeis = token.papeis as any[]; return session; },
  },
  secret: process.env.NEXTAUTH_SECRET,
});
export { handler as GET, handler as POST };

'@ | Set-Content -Path "src/app/api/auth/[...nextauth]/route.ts" -Encoding UTF8
New-Item -ItemType Directory -Force -Path "src/app" | Out-Null
@'
@tailwind base;
@tailwind components;
@tailwind utilities;

'@ | Set-Content -Path "src/app/globals.css" -Encoding UTF8
New-Item -ItemType Directory -Force -Path "src/app" | Out-Null
@'
import type { Metadata } from "next";
import "./globals.css";
export const metadata: Metadata = { title: "Ztrix Escolar", description: "Sistema de Gestão Escolar" };
export default function RootLayout({ children }: { children: React.ReactNode }) {
  return <html lang="pt-BR"><body>{children}</body></html>;
}

'@ | Set-Content -Path "src/app/layout.tsx" -Encoding UTF8
New-Item -ItemType Directory -Force -Path "src/app" | Out-Null
@'
import { redirect } from "next/navigation";
export default function Home() { redirect("/login"); }

'@ | Set-Content -Path "src/app/page.tsx" -Encoding UTF8
New-Item -ItemType Directory -Force -Path "src/lib" | Out-Null
@'
import { PrismaClient } from "@prisma/client";
const g = globalThis as any;
export const prisma = g.prisma ?? new PrismaClient({ log: ["error"] });
if (process.env.NODE_ENV !== "production") g.prisma = prisma;
export default prisma;

'@ | Set-Content -Path "src/lib/prisma.ts" -Encoding UTF8
New-Item -ItemType Directory -Force -Path "src" | Out-Null
@'
import { withAuth } from "next-auth/middleware";
export default withAuth({ callbacks: { authorized: ({ token }) => !!token } });
export const config = { matcher: ["/((?!api/auth|login|_next/static|_next/image|favicon.ico).*)"] };

'@ | Set-Content -Path "src/middleware.ts" -Encoding UTF8
New-Item -ItemType Directory -Force -Path "src/types" | Out-Null
@'
import "next-auth";
declare module "next-auth" {
  interface Session { user: { id_usuario: string; name?: string | null; email?: string | null; papeis: any[] } }
}

'@ | Set-Content -Path "src/types/next-auth.d.ts" -Encoding UTF8
@'
import type { Config } from "tailwindcss";
const config: Config = { content: ["./src/**/*.{js,ts,jsx,tsx,mdx}"], theme: { extend: {} }, plugins: [] };
export default config;

'@ | Set-Content -Path "tailwind.config.ts" -Encoding UTF8
@'
{
  "compilerOptions": {
    "target": "ES2020","lib": ["dom","dom.iterable","esnext"],"allowJs": true,"skipLibCheck": true,
    "strict": true,"noEmit": true,"esModuleInterop": true,"module": "esnext","moduleResolution": "bundler",
    "resolveJsonModule": true,"isolatedModules": true,"jsx": "preserve","incremental": true,
    "plugins": [{"name": "next"}],"paths": {"@/*": ["./src/*"]}
  },
  "include": ["next-env.d.ts","**/*.ts","**/*.tsx",".next/types/**/*.ts"],
  "exclude": ["node_modules"]
}

'@ | Set-Content -Path "tsconfig.json" -Encoding UTF8
git add -A
git commit -m "Ztrix: sistema completo - login dashboard auth"
git push origin master:main
Write-Host "PUSH CONCLUIDO!" -ForegroundColor Green