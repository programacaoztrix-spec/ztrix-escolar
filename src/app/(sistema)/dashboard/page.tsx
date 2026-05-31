import { getServerSession } from "next-auth";
import { redirect } from "next/navigation";
export default async function DashboardPage() {
  const session = await getServerSession();
  if (!session) redirect("/login");
  const modulos = ["Alunos","Professores","Turmas","MatrÃ­culas","FrequÃªncia","Notas","Financeiro","Comunicados","Biblioteca","Portaria","Almoxarifado","NFS-e"];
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

