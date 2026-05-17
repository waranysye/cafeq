import type { Metadata } from "next";
import "./globals.css";
import BranchSelect from "../components/BranchSelect";
import NotificationBell from "../components/NotificationBell";

export const metadata: Metadata = {
  title: "CafeQ Admin",
  description: "CafeQ Admin Control Dashboard",
};

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  return (
    <html lang="en" className="h-full antialiased">
      <body className="min-h-full flex h-screen overflow-hidden font-sans bg-cafe-light text-cafe-dark">
        {/* Sidebar */}
        <aside className="w-64 bg-cafe-dark text-cafe-light flex flex-col">
          <div className="h-20 flex items-center px-8 border-b border-white/10">
            <svg className="w-6 h-6 mr-3 text-cafe-accent" fill="none" stroke="currentColor" viewBox="0 0 24 24" xmlns="http://www.w3.org/2000/svg"><path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M13 10V3L4 14h7v7l9-11h-7z"></path></svg>
            <span className="text-2xl font-serif font-bold tracking-tight">CafeQ</span>
            <span className="ml-2 text-xs font-medium px-2 py-0.5 rounded-full bg-cafe-accent text-white">PRO</span>
          </div>
          <nav className="flex-1 py-8 px-4 space-y-2 overflow-y-auto">
            <NavItem href="/dashboard" icon="dashboard" label="Dashboard" />
            <NavItem href="/" icon="queue" label="Host Stand" />
            <NavItem href="/kds" icon="kds" label="Kitchen (KDS)" />
            <NavItem href="/reservations" icon="calendar" label="Reservations" />
            <NavItem href="/menu" icon="menu" label="Menu Master" />
            <NavItem href="/vouchers" icon="ticket" label="Voucher Master" />
            <NavItem href="/customers" icon="users" label="Customers" />
          </nav>
          <div className="p-4 border-t border-white/10">
            <a href="/login" className="flex items-center justify-between px-4 py-3 rounded-xl bg-white/5 hover:bg-red-500/10 hover:text-red-400 group transition">
              <div className="flex items-center space-x-3">
                <div className="w-10 h-10 rounded-full bg-cafe-accent group-hover:bg-red-500 flex items-center justify-center font-bold text-sm text-white transition">
                  PR
                </div>
                <div>
                  <p className="text-sm font-semibold">Prema Admin</p>
                  <p className="text-xs text-white/50 group-hover:text-red-400/70">premaadmin@gmail.com</p>
                </div>
              </div>
              <svg className="w-5 h-5 opacity-0 group-hover:opacity-100 transition" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M17 16l4-4m0 0l-4-4m4 4H7m6 4v1a3 3 0 01-3 3H6a3 3 0 01-3-3V7a3 3 0 013-3h4a3 3 0 013 3v1"></path></svg>
            </a>
          </div>
        </aside>

        {/* Main Content Area */}
        <div className="flex-1 flex flex-col h-screen overflow-hidden">
          {/* Header */}
          <header className="h-20 bg-white border-b border-cafe-border flex items-center justify-between px-8 z-10">
            <div>
              <h1 className="text-xl font-serif font-bold text-cafe-dark">Host Stand & Live Map</h1>
              <p className="text-sm text-gray-500 font-medium">Manage walk-ins and table assignments</p>
            </div>
            <div className="flex items-center space-x-6">
              {/* Branch Switcher */}
              <BranchSelect />
              
              <NotificationBell />
            </div>
          </header>

          {/* Page Content */}
          <main className="flex-1 overflow-auto bg-cafe-surface/30">
            {children}
          </main>
        </div>
      </body>
    </html>
  );
}

function NavItem({ href, icon, label, isActive = false }: { href: string; icon: string; label: string; isActive?: boolean }) {
  const getIcon = (type: string) => {
    switch (type) {
      case 'dashboard': return <path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M4 6a2 2 0 012-2h2a2 2 0 012 2v2a2 2 0 01-2 2H6a2 2 0 01-2-2V6zM14 6a2 2 0 012-2h2a2 2 0 012 2v2a2 2 0 01-2 2h-2a2 2 0 01-2-2V6zM4 16a2 2 0 012-2h2a2 2 0 012 2v2a2 2 0 01-2 2H6a2 2 0 01-2-2v-2zM14 16a2 2 0 012-2h2a2 2 0 012 2v2a2 2 0 01-2 2h-2a2 2 0 01-2-2v-2z"></path>;
      case 'queue': return <path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M17 20h5v-2a3 3 0 00-5.356-1.857M17 20H7m10 0v-2c0-.656-.126-1.283-.356-1.857M7 20H2v-2a3 3 0 015.356-1.857M7 20v-2c0-.656.126-1.283.356-1.857m0 0a5.002 5.002 0 019.288 0M15 7a3 3 0 11-6 0 3 3 0 016 0zm6 3a2 2 0 11-4 0 2 2 0 014 0zM7 10a2 2 0 11-4 0 2 2 0 014 0z"></path>;
      case 'kds': return <path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M9 5H7a2 2 0 00-2 2v12a2 2 0 002 2h10a2 2 0 002-2V7a2 2 0 00-2-2h-2M9 5a2 2 0 002 2h2a2 2 0 002-2M9 5a2 2 0 012-2h2a2 2 0 012 2m-3 7h3m-3 4h3m-6-4h.01M9 16h.01"></path>;
      case 'calendar': return <path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M8 7V3m8 4V3m-9 8h10M5 21h14a2 2 0 002-2V7a2 2 0 00-2-2H5a2 2 0 00-2 2v12a2 2 0 002 2z"></path>;
      case 'menu': return <path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M4 6h16M4 10h16M4 14h16M4 18h16"></path>;
      case 'ticket': return <path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M15 5v2m0 4v2m0 4v2M5 5a2 2 0 00-2 2v3a2 2 0 110 4v3a2 2 0 002 2h14a2 2 0 002-2v-3a2 2 0 110-4V7a2 2 0 00-2-2H5z"></path>;
      case 'users': return <path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M12 4.354a4 4 0 110 5.292M15 21H3v-1a6 6 0 0112 0v1zm0 0h6v-1a6 6 0 00-9-5.197M13 7a4 4 0 11-8 0 4 4 0 018 0z"></path>;
      default: return <path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M13 10V3L4 14h7v7l9-11h-7z"></path>;
    }
  };

  return (
    <a href={href} className={`flex items-center px-4 py-3 rounded-xl transition ${isActive ? 'bg-cafe-accent text-white font-semibold shadow-lg shadow-cafe-accent/20' : 'text-white/70 hover:bg-white/5 hover:text-white'}`}>
      <svg className={`w-5 h-5 mr-3 ${isActive ? 'text-white' : 'text-white/50'}`} fill="none" stroke="currentColor" viewBox="0 0 24 24">
        {getIcon(icon)}
      </svg>
      {label}
    </a>
  );
}
