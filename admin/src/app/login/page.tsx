'use client';
import { useState } from 'react';

export default function AdminLogin() {
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [error, setError] = useState('');
  const [isLoading, setIsLoading] = useState(false);

  const handleLogin = async (e: React.FormEvent) => {
    e.preventDefault();
    setIsLoading(true);
    setError('');

    // Simulate API call for now (can be replaced with real backend fetch later)
    setTimeout(() => {
      if (email === 'premaadmin@gmail.com' && password === 'prema123') {
        window.location.href = '/';
      } else {
        setError('Invalid admin credentials.');
        setIsLoading(false);
      }
    }, 1000);
  };

  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center bg-cafe-light font-sans">
      <div className="w-full max-w-md p-8 bg-white rounded-3xl shadow-xl shadow-black/5 border border-cafe-border">
        <div className="text-center mb-8">
          <div className="inline-flex items-center justify-center w-16 h-16 rounded-full bg-cafe-dark mb-4 shadow-lg shadow-cafe-dark/30">
            <svg className="w-8 h-8 text-cafe-accent" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M13 10V3L4 14h7v7l9-11h-7z" />
            </svg>
          </div>
          <h1 className="text-3xl font-serif font-bold text-cafe-dark">CafeQ Admin</h1>
          <p className="text-gray-500 mt-2 font-medium">Please sign in to access the control panel</p>
        </div>

        {error && (
          <div className="mb-6 p-4 bg-red-50 border border-red-100 text-red-600 text-sm font-semibold rounded-xl text-center">
            {error}
          </div>
        )}

        <form onSubmit={handleLogin} className="space-y-5">
          <div>
            <label className="block text-sm font-bold text-cafe-dark mb-1.5">Email Address</label>
            <input
              type="email"
              required
              className="w-full px-4 py-3 rounded-xl border border-cafe-border bg-cafe-surface/50 focus:bg-white focus:outline-none focus:ring-2 focus:ring-cafe-accent transition"
              placeholder="admin@cafeq.com"
              value={email}
              onChange={(e) => setEmail(e.target.value)}
            />
          </div>
          
          <div>
            <label className="block text-sm font-bold text-cafe-dark mb-1.5">Password</label>
            <input
              type="password"
              required
              className="w-full px-4 py-3 rounded-xl border border-cafe-border bg-cafe-surface/50 focus:bg-white focus:outline-none focus:ring-2 focus:ring-cafe-accent transition"
              placeholder="••••••••"
              value={password}
              onChange={(e) => setPassword(e.target.value)}
            />
          </div>

          <button
            type="submit"
            disabled={isLoading}
            className="w-full py-3.5 mt-2 bg-cafe-dark text-white font-bold rounded-xl hover:bg-cafe-dark/90 transition shadow-lg shadow-cafe-dark/20 flex items-center justify-center"
          >
            {isLoading ? (
              <svg className="animate-spin h-5 w-5 text-white" xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24"><circle className="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" strokeWidth="4"></circle><path className="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path></svg>
            ) : (
              'Sign In to Dashboard'
            )}
          </button>
        </form>

        <div className="mt-8 pt-6 border-t border-gray-100 text-center">
          <p className="text-xs text-gray-400 font-medium">&copy; 2026 CafeQ Management Systems. All rights reserved.</p>
        </div>
      </div>
    </div>
  );
}
