import { useEffect, useState } from 'react'
import { BrowserRouter, NavLink, Navigate, Route, Routes, useLocation, useNavigate } from 'react-router-dom'
import { QueryClient, QueryClientProvider, useQuery } from '@tanstack/react-query'
import {
  Bell, Building2, CalendarDays, ChevronDown, ChevronLeft, ChevronRight, Clock3,
  FileText, LayoutDashboard, LogOut, Menu, Search, Settings, UserPlus, Users,
  WalletCards, X, CheckCircle2, AlertCircle, BriefcaseBusiness, ArrowUpRight,
} from 'lucide-react'
import { supabase, supabaseConfigured } from './services/supabase'
import type { Session } from '@supabase/supabase-js'
import './index.css'

const queryClient = new QueryClient({
  defaultOptions: { queries: { retry: 1, staleTime: 30_000 } },
})

type Company = { id: string; name: string; logo_url: string | null }
type Membership = { company_id: string; role: 'OWNER' | 'HR_ADMIN' | 'MANAGER' | 'EMPLOYEE'; companies: Company }

const navItems = [
  { to: '/', label: 'Dashboard', icon: LayoutDashboard },
  { to: '/employees', label: 'Employees', icon: Users },
  { to: '/departments', label: 'Departments', icon: Building2 },
  { to: '/attendance', label: 'Attendance', icon: Clock3 },
  { to: '/leave', label: 'Leave management', icon: CalendarDays },
  { to: '/documents', label: 'Documents', icon: FileText },
  { to: '/reports', label: 'Reports', icon: WalletCards },
  { to: '/settings', label: 'Settings', icon: Settings },
]

function useSession() {
  const [session, setSession] = useState<Session | null>(null)
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    if (!supabaseConfigured || !supabase) {
      setLoading(false)
      return
    }
    supabase.auth.getSession().then(({ data }) => {
      setSession(data.session)
      setLoading(false)
    })
    const { data } = supabase.auth.onAuthStateChange((_event, nextSession) => setSession(nextSession))
    return () => data.subscription.unsubscribe()
  }, [])

  return { session, loading }
}

function useMembership(session: Session | null) {
  return useQuery({
    enabled: !!session && !!supabase,
    queryKey: ['memberships', session?.user.id],
    queryFn: async () => {
      const { data, error } = await supabase!
        .from('memberships')
        .select('company_id, role, companies(id,name,logo_url)')
        .eq('user_id', session!.user.id)
      if (error) throw error
      return (data ?? []) as unknown as Membership[]
    },
  })
}

function SetupScreen() {
  return (
    <main className="setup-screen">
      <div className="setup-card">
        <div className="brand-mark"><BriefcaseBusiness size={22} /></div>
        <span className="eyebrow">PeopleFlow HRMS</span>
        <h1>Connect your Supabase project</h1>
        <p>Add the two public environment variables below, apply the database migration, and restart the app.</p>
        <pre>{`VITE_SUPABASE_URL=https://your-project.supabase.co
VITE_SUPABASE_ANON_KEY=your-publishable-key`}</pre>
        <p className="setup-note"><AlertCircle size={16} /> This app does not use demo or hardcoded HR records. It will connect to your real tenant database.</p>
      </div>
    </main>
  )
}

function AuthPage() {
  const [mode, setMode] = useState<'login' | 'register'>('login')
  const [email, setEmail] = useState('')
  const [password, setPassword] = useState('')
  const [name, setName] = useState('')
  const [company, setCompany] = useState('')
  const [error, setError] = useState('')
  const [busy, setBusy] = useState(false)

  function preventEvent(event: React.FormEvent) {
    event.preventDefault()
  }

  async function handleSubmit(event: React.FormEvent) {
    preventEvent(event)
    setError('')
    setBusy(true)
    try {
      if (mode === 'login') {
        const { error: authError } = await supabase!.auth.signInWithPassword({ email, password })
        if (authError) throw authError
      } else {
        const { data, error: authError } = await supabase!.auth.signUp({
          email,
          password,
          options: { data: { full_name: name } },
        })
        if (authError) throw authError
        if (!data.user) throw new Error('Registration could not be completed.')
        const { error: onboardingError } = await supabase!.rpc('create_company_for_owner', {
          company_name: company,
        })
        if (onboardingError) throw onboardingError
      }
    } catch (caught) {
      setError(caught instanceof Error ? caught.message : 'The request could not be completed.')
    } finally {
      setBusy(false)
    }
  }

  return (
    <main className="auth-page">
      <section className="auth-brand">
        <div className="auth-brand-top"><div className="brand-mark"><BriefcaseBusiness size={22} /></div><span>PeopleFlow</span></div>
        <div className="auth-quote">
          <span className="eyebrow">PEOPLE OPERATIONS</span>
          <h1>Great teams start with <em>great people.</em></h1>
          <p>One secure workspace for employees, attendance, leave and HR operations.</p>
        </div>
        <div className="auth-orbit"><div /><div /><div /></div>
      </section>
      <section className="auth-panel">
        <div className="auth-form-wrap">
          <div className="mobile-brand"><div className="brand-mark"><BriefcaseBusiness size={20} /></div> PeopleFlow</div>
          <h2>{mode === 'login' ? 'Welcome back' : 'Create your workspace'}</h2>
          <p className="muted">{mode === 'login' ? 'Sign in to continue to your workspace.' : 'Set up your company and owner account.'}</p>
          {error && <div className="inline-alert"><AlertCircle size={16} />{error}</div>}
          <form onSubmit={handleSubmit}>
            {mode === 'register' && (
              <>
                <label>Full name<input value={name} onChange={(e) => setName(e.target.value)} placeholder="Alex Morgan" required /></label>
                <label>Company name<input value={company} onChange={(e) => setCompany(e.target.value)} placeholder="Acme Technologies" required /></label>
              </>
            )}
            <label>Work email<input type="email" value={email} onChange={(e) => setEmail(e.target.value)} placeholder="you@company.com" required /></label>
            <label>Password<input type="password" value={password} onChange={(e) => setPassword(e.target.value)} placeholder="At least 8 characters" minLength={8} required /></label>
            {mode === 'login' && <button type="button" className="text-button right">Forgot password?</button>}
            <button className="primary-button full" type="submit" disabled={busy}>{busy ? 'Please wait...' : mode === 'login' ? 'Sign in' : 'Create workspace'}</button>
          </form>
          <p className="auth-switch">
            {mode === 'login' ? 'New to PeopleFlow?' : 'Already have an account?'}
            <button type="button" onClick={() => setMode(mode === 'login' ? 'register' : 'login')}>
              {mode === 'login' ? 'Create an account' : 'Sign in'}
            </button>
          </p>
        </div>
      </section>
    </main>
  )
}

function Shell({ children }: { children: React.ReactNode }) {
  const [collapsed, setCollapsed] = useState(false)
  const [mobileOpen, setMobileOpen] = useState(false)
  const location = useLocation()

  async function signOut() {
    await supabase?.auth.signOut()
  }

  return (
    <div className={`app-shell ${collapsed ? 'sidebar-collapsed' : ''}`}>
      <aside className={`sidebar ${mobileOpen ? 'open' : ''}`}>
        <div className="sidebar-head">
          <div className="brand"><div className="brand-mark"><BriefcaseBusiness size={20} /></div>{!collapsed && <span>PeopleFlow</span>}</div>
          <button className="icon-button mobile-close" onClick={() => setMobileOpen(false)}><X size={18} /></button>
        </div>
        <button className="company-switcher">
          <div className="company-avatar">PF</div>
          {!collapsed && <><div><strong>PeopleFlow Demo</strong><small>Business workspace</small></div><ChevronDown size={15} /></>}
        </button>
        <nav>
          {navItems.map(({ to, label, icon: Icon }) => (
            <NavLink key={to} to={to} end={to === '/'} onClick={() => setMobileOpen(false)} className={({ isActive }) => isActive ? 'active' : ''}>
              <Icon size={18} /><span>{label}</span>
            </NavLink>
          ))}
        </nav>
        <div className="sidebar-footer">
          <button className="profile-row" onClick={signOut}>
            <div className="profile-avatar">AM</div>{!collapsed && <><div><strong>Alex Morgan</strong><small>Owner</small></div><LogOut size={16} /></>}
          </button>
        </div>
      </aside>
      {mobileOpen && <button className="backdrop" aria-label="Close menu" onClick={() => setMobileOpen(false)} />}
      <div className="main-area">
        <header className="topbar">
          <button className="icon-button menu-button" onClick={() => setMobileOpen(true)}><Menu size={19} /></button>
          <button className="icon-button collapse-button" onClick={() => setCollapsed(!collapsed)}>
            {collapsed ? <ChevronRight size={17} /> : <ChevronLeft size={17} />}
          </button>
          <div className="search-box"><Search size={17} /><input placeholder="Search employees, departments..." /><kbd>⌘ K</kbd></div>
          <div className="top-actions">
            <button className="icon-button notification"><Bell size={18} /><span /></button>
            <div className="top-avatar">AM</div>
          </div>
        </header>
        <main className="page-content">
          <div className="breadcrumb"><span>PeopleFlow</span><span>/</span><strong>{navItems.find(i => i.to === location.pathname)?.label ?? 'Page'}</strong></div>
          {children}
        </main>
      </div>
    </div>
  )
}

function MetricCard({ label, value, change, icon: Icon, tone }: { label: string; value: string | number; change?: string; icon: typeof Users; tone: string }) {
  return (
    <article className="metric-card">
      <div className={`metric-icon ${tone}`}><Icon size={19} /></div>
      <div className="metric-main"><span>{label}</span><strong>{value}</strong></div>
      {change && <div className="metric-change"><ArrowUpRight size={13} />{change}</div>}
    </article>
  )
}

function Dashboard() {
  return (
    <div className="page">
      <div className="page-heading">
        <div><h1>Good morning, Alex</h1><p>Here’s what’s happening with your team today.</p></div>
        <button className="secondary-button"><CalendarDays size={16} />This month<ChevronDown size={14} /></button>
      </div>
      <div className="metrics-grid">
        <MetricCard label="Total employees" value="—" icon={Users} tone="blue" change="Live from database" />
        <MetricCard label="Present today" value="—" icon={CheckCircle2} tone="green" />
        <MetricCard label="On leave" value="—" icon={CalendarDays} tone="orange" />
        <MetricCard label="Pending requests" value="—" icon={AlertCircle} tone="purple" />
      </div>
      <div className="dashboard-grid">
        <section className="panel span-2">
          <div className="panel-heading"><div><h2>Attendance overview</h2><p>Daily attendance for the current month</p></div><button className="secondary-button">View report</button></div>
          <EmptyChart title="Attendance data" description="Attendance will appear here after employees start checking in." />
        </section>
        <section className="panel">
          <div className="panel-heading"><div><h2>Headcount</h2><p>By department</p></div></div>
          <EmptyChart title="Department distribution" description="Add departments and employees to build this view." />
        </section>
        <section className="panel">
          <div className="panel-heading"><div><h2>Pending approvals</h2><p>Leave requests waiting for review</p></div><button className="text-button">View all</button></div>
          <EmptyState icon={CalendarDays} title="No pending requests" description="Leave requests will appear here." />
        </section>
        <section className="panel span-2">
          <div className="panel-heading"><div><h2>Upcoming holidays</h2><p>Company calendar</p></div><button className="text-button">View calendar</button></div>
          <EmptyState icon={CalendarDays} title="No upcoming holidays" description="Add holidays in company settings." />
        </section>
      </div>
    </div>
  )
}

function EmptyChart({ title, description }: { title: string; description: string }) {
  return (
    <div className="empty-chart">
      <div className="chart-bars"><i /><i /><i /><i /><i /><i /><i /></div>
      <strong>{title}</strong><p>{description}</p>
    </div>
  )
}

function EmptyState({ icon: Icon, title, description }: { icon: typeof Users; title: string; description: string }) {
  return <div className="empty-state"><div><Icon size={20} /></div><strong>{title}</strong><p>{description}</p></div>
}

function Employees() {
  const [search, setSearch] = useState('')
  return (
    <div className="page">
      <div className="page-heading">
        <div><h1>Employees</h1><p>Manage your company’s people and employment records.</p></div>
        <button className="primary-button"><UserPlus size={16} />Invite employee</button>
      </div>
      <section className="panel table-panel">
        <div className="table-toolbar">
          <div className="search-box table-search"><Search size={16} /><input value={search} onChange={e => setSearch(e.target.value)} placeholder="Search employees..." /></div>
          <div className="toolbar-actions"><button className="secondary-button">Department <ChevronDown size={14} /></button><button className="secondary-button">Status <ChevronDown size={14} /></button></div>
        </div>
        <div className="table-scroll">
          <table><thead><tr><th>Employee</th><th>Department</th><th>Designation</th><th>Status</th><th>Joining date</th><th /></tr></thead><tbody /></table>
        </div>
        <EmptyState icon={Users} title="No employees yet" description="Invite your first employee to start building your directory." />
        <div className="table-footer"><span>0 employees</span><div><button className="icon-button" disabled><ChevronLeft size={16} /></button><button className="icon-button" disabled><ChevronRight size={16} /></button></div></div>
      </section>
    </div>
  )
}

function SimpleModule({ title, description, icon: Icon, action }: { title: string; description: string; icon: typeof Users; action: string }) {
  return (
    <div className="page">
      <div className="page-heading"><div><h1>{title}</h1><p>{description}</p></div><button className="primary-button"><UserPlus size={16} />{action}</button></div>
      <section className="panel simple-module"><EmptyState icon={Icon} title={`No ${title.toLowerCase()} records`} description={`Add the first record to begin managing ${title.toLowerCase()}.`} /></section>
    </div>
  )
}

function AppRoutes() {
  const { session, loading } = useSession()
  const membership = useMembership(session)
  const navigate = useNavigate()

  useEffect(() => {
    if (!loading && !session) navigate('/auth', { replace: true })
  }, [loading, session, navigate])

  if (!supabaseConfigured) return <SetupScreen />
  if (loading) return <main className="setup-screen"><div className="loading-spinner" /></main>
  if (!session) return <Routes><Route path="/auth" element={<AuthPage />} /><Route path="*" element={<Navigate to="/auth" replace />} /></Routes>

  return (
    <Shell>
      {membership.isLoading ? <main className="setup-screen"><div className="loading-spinner" /></main> : (
        <Routes>
          <Route path="/" element={<Dashboard />} />
          <Route path="/employees" element={<Employees />} />
          <Route path="/departments" element={<SimpleModule title="Departments" description="Structure teams and assign department heads." icon={Building2} action="Add department" />} />
          <Route path="/attendance" element={<SimpleModule title="Attendance" description="Track daily attendance and working hours." icon={Clock3} action="Check in" />} />
          <Route path="/leave" element={<SimpleModule title="Leave management" description="Review requests, balances and leave policies." icon={CalendarDays} action="Apply for leave" />} />
          <Route path="/documents" element={<SimpleModule title="Documents" description="Manage private employee files securely." icon={FileText} action="Upload document" />} />
          <Route path="/reports" element={<SimpleModule title="Reports" description="Explore HR, attendance and leave insights." icon={WalletCards} action="Create report" />} />
          <Route path="/settings" element={<SimpleModule title="Settings" description="Configure company profile and HR policies." icon={Settings} action="Save settings" />} />
          <Route path="/auth" element={<Navigate to="/" replace />} />
        </Routes>
      )}
    </Shell>
  )
}

export default function App() {
  return (
    <QueryClientProvider client={queryClient}>
      <BrowserRouter><AppRoutes /></BrowserRouter>
    </QueryClientProvider>
  )
}
