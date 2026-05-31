import type { Metadata } from "next";
import "./globals.css";
export const metadata: Metadata = { title: "Ztrix Escolar", description: "Sistema de GestÃ£o Escolar" };
export default function RootLayout({ children }: { children: React.ReactNode }) {
  return <html lang="pt-BR"><body>{children}</body></html>;
}

