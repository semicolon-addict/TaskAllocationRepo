import { lazy, Suspense, useEffect, useState } from 'react';
import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import {
  Activity,
  AlertTriangle,
  BookOpen,
  CheckCircle,
  Droplets,
  FileText,
  History,
  HeartPulse,
  LogOut,
  Plus,
  Save,
  ShieldCheck,
  SlidersHorizontal,
  Stethoscope
} from 'lucide-react';
import { api, getStoredAuth, logout, onAuthExpired, scheduleProactiveRefresh, storeAuth } from './api';
import type { Alert, Article, Condition, Dashboard, HistorySession, ParameterDefinition, Profile, TokenResponse } from './types';

type View = 'dashboard' | 'profile' | 'monitoring' | 'history' | 'education' | 'admin';
const TrendChart = lazy(() => import('./TrendChart'));

const riskTone: Record<string, string> = {
  LOW: 'bg-emerald-50 text-emerald-700',
  MODERATE: 'bg-marigold/20 text-yellow-800',
  HIGH: 'bg-orange-100 text-orange-800',
  CRITICAL: 'bg-pulse/15 text-red-800'
};

export default function App() {
  const initialAuth = getStoredAuth();
  const [token, setToken] = useState(initialAuth.token);
  const [role, setRole] = useState(initialAuth.role);
  const [view, setView] = useState<View>('dashboard');

  useEffect(() => {
    if (token) {
      scheduleProactiveRefresh();
    }
    return onAuthExpired(() => {
      setToken(null);
      setRole(null);
    });
  }, [token]);

  const handleLogout = async () => {
    await logout();
    setToken(null);
    setRole(null);
  };

  if (!token && view === 'education') {
    return <PublicEducationScreen onBack={() => setView('dashboard')} />;
  }

  if (!token) {
    return <AuthScreen onAuth={(tokens, mode) => {
      storeAuth(tokens);
      setToken(tokens.accessToken);
      setRole(tokens.role);
      setView(mode === 'register' ? 'profile' : 'dashboard');
    }} openEducation={() => setView('education')} />;
  }

  return (
    <Shell role={role} view={view} setView={setView} onLogout={handleLogout}>
      {view === 'dashboard' && <DashboardView openMonitoring={() => setView('monitoring')} openProfile={() => setView('profile')} openRisk={() => setView('monitoring')} openEducation={() => setView('education')} />}
      {view === 'profile' && <ProfileView openTracking={() => setView('monitoring')} />}
      {view === 'monitoring' && <TrackingView openProfile={() => setView('profile')} />}
      {view === 'history' && <HistoryPage />}
      {view === 'education' && <EducationView />}
      {view === 'admin' && role === 'ADMIN' && <AdminView />}
    </Shell>
  );
}

function AuthScreen({ onAuth, openEducation }: { onAuth: (tokens: TokenResponse, mode: 'login' | 'register') => void; openEducation: () => void }) {
  const [mode, setMode] = useState<'login' | 'register'>('register');
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const mutation = useMutation({
    mutationFn: () => api<TokenResponse>(`/api/auth/${mode}`, {
      method: 'POST',
      body: JSON.stringify({ email, password })
    }),
    onSuccess: (tokens) => onAuth(tokens, mode)
  });

  return (
    <main className="min-h-screen bg-[radial-gradient(circle_at_top_left,#d8f3e6,transparent_36%),linear-gradient(135deg,#f8fbf7_0%,#eef6f5_48%,#fff7e6_100%)] px-5 py-8">
      <section className="mx-auto grid min-h-[calc(100vh-4rem)] max-w-6xl grid-cols-1 items-center gap-8 lg:grid-cols-[1fr_420px]">
        <div className="max-w-2xl">
          <div className="mb-5 inline-flex items-center gap-2 rounded-full border border-clinic/20 bg-white/70 px-3 py-1 text-sm font-semibold text-clinic">
            <HeartPulse size={16} /> UTI Health
          </div>
          <h1 className="text-4xl font-bold leading-tight text-ink sm:text-5xl">
            Urinary health monitoring with risk-aware daily care.
          </h1>
          <div className="mt-8 grid gap-3 sm:grid-cols-3">
            {[
              ['Risk', 'Weighted onboarding and daily scores'],
              ['Alerts', 'Runtime rules with linked guidance'],
              ['Trends', 'Hydration, pain, temperature history']
            ].map(([title, text]) => (
              <div key={title} className="rounded-lg border border-white/70 bg-white/75 p-4 shadow-sm">
                <p className="text-sm font-bold text-ink">{title}</p>
                <p className="mt-1 text-sm text-slate-600">{text}</p>
              </div>
            ))}
          </div>
        </div>

        <form
          className="panel p-6"
          onSubmit={(event) => {
            event.preventDefault();
            mutation.mutate();
          }}
        >
          <div className="mb-5 flex rounded-md bg-slate-100 p-1">
            <button type="button" className={`flex-1 rounded px-3 py-2 text-sm font-semibold ${mode === 'register' ? 'bg-white text-clinic shadow-sm' : 'text-slate-500'}`} onClick={() => setMode('register')}>
              Register
            </button>
            <button type="button" className={`flex-1 rounded px-3 py-2 text-sm font-semibold ${mode === 'login' ? 'bg-white text-clinic shadow-sm' : 'text-slate-500'}`} onClick={() => setMode('login')}>
              Login
            </button>
          </div>
          <label className="label" htmlFor="email">Email</label>
          <input id="email" className="field mt-1" value={email} onChange={(event) => setEmail(event.target.value)} type="email" required />
          <label className="label mt-4 block" htmlFor="password">Password</label>
          <input id="password" className="field mt-1" value={password} onChange={(event) => setPassword(event.target.value)} type="password" required />
          {mutation.error && <p className="mt-3 text-sm text-red-700">{mutation.error.message}</p>}
          <button className="btn-primary mt-5 w-full" disabled={mutation.isPending}>
            <ShieldCheck size={17} /> {mode === 'register' ? 'Create Account' : 'Login'}
          </button>
          <p className="mt-4 text-xs text-slate-500">Admin seed: admin@uti.local / Admin@12345</p>
          <button type="button" className="btn-quiet mt-3 w-full" onClick={openEducation}>
            <BookOpen size={17} /> Browse UTI education
          </button>
        </form>
      </section>
    </main>
  );
}

function PublicEducationScreen({ onBack }: { onBack: () => void }) {
  return (
    <main className="min-h-screen bg-[#f8fbf7] px-4 py-6 text-ink sm:px-6">
      <section className="mx-auto max-w-5xl space-y-6">
        <div className="flex flex-col justify-between gap-3 sm:flex-row sm:items-center">
          <div className="flex items-center gap-3 text-lg font-bold">
            <span className="flex h-9 w-9 items-center justify-center rounded-md bg-clinic text-white"><HeartPulse size={20} /></span>
            UTI Health Education
          </div>
          <button className="btn-quiet" onClick={onBack}>Back to login</button>
        </div>
        <EducationView />
      </section>
    </main>
  );
}

function Shell({
  children,
  role,
  view,
  setView,
  onLogout
}: {
  children: React.ReactNode;
  role: string | null;
  view: View;
  setView: (view: View) => void;
  onLogout: () => void;
}) {
  const items: Array<[View, string, React.ReactNode]> = [
    ['dashboard', 'Dashboard', <Activity size={18} />],
    ['monitoring', 'Tracking', <Plus size={18} />],
    ['history', 'History', <History size={18} />],
    ['profile', 'Profile', <Stethoscope size={18} />],
    ['education', 'Education', <BookOpen size={18} />]
  ];
  if (role === 'ADMIN') items.push(['admin', 'Admin', <SlidersHorizontal size={18} />]);

  return (
    <div className="min-h-screen bg-[#f8fbf7] text-ink">
      <aside className="fixed inset-y-0 left-0 hidden w-64 border-r border-slate-200 bg-white px-4 py-5 lg:block">
        <div className="flex items-center gap-3 px-2 text-lg font-bold">
          <span className="flex h-9 w-9 items-center justify-center rounded-md bg-clinic text-white"><HeartPulse size={20} /></span>
          UTI Health
        </div>
        <nav className="mt-8 space-y-1">
          {items.map(([key, label, icon]) => (
            <button key={key} className={`flex w-full items-center gap-3 rounded-md px-3 py-2 text-left text-sm font-semibold transition ${view === key ? 'bg-mint text-clinic' : 'text-slate-600 hover:bg-slate-50'}`} onClick={() => setView(key)}>
              {icon} {label}
            </button>
          ))}
        </nav>
        <button className="btn-quiet absolute bottom-5 left-4 right-4" onClick={onLogout}>
          <LogOut size={17} /> Logout
        </button>
      </aside>
      <div className="lg:pl-64">
        <header className="sticky top-0 z-10 border-b border-slate-200 bg-white/85 px-4 py-3 backdrop-blur lg:hidden">
          <div className="flex items-center justify-between">
            <strong>UTI Health</strong>
            <button className="btn-quiet" onClick={onLogout}><LogOut size={16} /></button>
          </div>
          <div className="mt-3 flex gap-2 overflow-x-auto pb-1">
            {items.map(([key, label]) => (
              <button key={key} className={`rounded-md px-3 py-2 text-sm font-semibold ${view === key ? 'bg-clinic text-white' : 'bg-white text-slate-600'}`} onClick={() => setView(key)}>
                {label}
              </button>
            ))}
          </div>
        </header>
        <main className="mx-auto max-w-7xl px-4 py-6 sm:px-6 lg:px-8">{children}</main>
      </div>
    </div>
  );
}

function DashboardView({ openMonitoring, openProfile, openRisk, openEducation }: { openMonitoring: () => void; openProfile: () => void; openRisk: () => void; openEducation: () => void }) {
  const { data, isLoading, error } = useQuery({
    queryKey: ['dashboard'],
    queryFn: () => api<Dashboard>('/api/dashboard'),
    retry: false
  });
  const { data: profile } = useQuery({ queryKey: ['profile'], queryFn: () => api<Profile>('/api/profile'), retry: false });
  const { data: latestRisk } = useQuery({ queryKey: ['risk'], queryFn: () => api<{ score: number; riskLevel: string }>('/api/risk-assessment/latest'), retry: false });

  if (isLoading) return <DashboardSkeleton />;
  if (error) return <OnboardingPanel openProfile={openProfile} openRisk={openRisk} openMonitoring={openMonitoring} profileDone={Boolean(profile)} riskDone={Boolean(latestRisk)} issue={error.message} />;
  if (!data) return null;
  const needsOnboarding = !profile || !latestRisk;

  return (
    <section className="space-y-6">
      <Header title="Dashboard" action={<button className="btn-primary" onClick={openMonitoring}><Plus size={17} /> New Entry</button>} />
      {needsOnboarding && <OnboardingPanel openProfile={openProfile} openRisk={openRisk} openMonitoring={openMonitoring} profileDone={Boolean(profile)} riskDone={Boolean(latestRisk)} />}
      <div className="grid gap-4 md:grid-cols-4">
        <RiskMetricCard score={data.currentRiskScore} level={data.currentRiskLevel} />
        <WaterProgressCard progress={data.waterGoalProgress} />
        <ActiveAlertMetric />
        <MetricCard label="Education" value={`${data.recentEducationalArticles.length}`} detail="Published articles" icon={<BookOpen size={20} />} />
      </div>

      {data.thirtyDayTrends.length === 0 && (
        <FirstEntryPrompt openMonitoring={openMonitoring} />
      )}

      <div className="grid gap-5 xl:grid-cols-[1.5fr_1fr]">
        <div className="panel p-5">
          <h2 className="text-lg font-bold">7-Day Trend</h2>
          {data.sevenDayTrends.length === 0 ? (
            <EmptyPanel
              title="No trend data yet"
              text="Submit your first daily monitoring entry to start building hydration, pain, temperature, and risk trends."
              action={<button className="btn-primary" onClick={openMonitoring}><Plus size={17} /> Create First Entry</button>}
            />
          ) : (
            <Suspense fallback={<SkeletonBlock className="mt-4 h-72" />}>
              <TrendChart data={data.sevenDayTrends} />
            </Suspense>
          )}
        </div>
        <ActiveAlertsPanel />
      </div>

      <AwarenessWidget articles={data.recentEducationalArticles} openEducation={openEducation} />

    </section>
  );
}

function RiskMetricCard({ score, level }: { score: number; level: string }) {
  return (
    <div className="panel p-4">
      <p className="label">Current Risk</p>
      <div className="mt-3 flex items-end justify-between gap-3">
        <p className="text-3xl font-bold">{score}</p>
        <RiskBadge level={level} />
      </div>
      <p className="mt-3 text-sm text-slate-500">Latest baseline or monitoring score</p>
    </div>
  );
}

function WaterProgressCard({ progress }: { progress: Dashboard['waterGoalProgress'] }) {
  const percent = Math.max(0, Math.min(Number(progress.percent ?? 0), 100));
  return (
    <div className="panel p-4">
      <div className="flex items-center justify-between">
        <p className="label">Hydration Goal</p>
        <Droplets className="text-clinic" size={20} />
      </div>
      <p className="mt-3 text-2xl font-bold">{progress.currentMl} ml</p>
      <div className="mt-3 h-2.5 overflow-hidden rounded-full bg-slate-200">
        <div className="h-full rounded-full bg-clinic transition-all" style={{ width: `${percent}%` }} />
      </div>
      <p className="mt-2 text-sm text-slate-500">{progress.goalMl} ml goal · {progress.percent}% complete</p>
    </div>
  );
}

function FirstEntryPrompt({ openMonitoring }: { openMonitoring: () => void }) {
  return (
    <div className="panel border-clinic/20 bg-mint/50 p-5">
      <div className="flex flex-col justify-between gap-4 sm:flex-row sm:items-center">
        <div>
          <h2 className="text-lg font-bold">Start daily tracking</h2>
          <p className="mt-1 text-sm text-slate-600">No monitoring entries are saved yet. Add one entry to unlock trend charts, hydration progress, and alert evaluation.</p>
        </div>
        <button className="btn-primary" onClick={openMonitoring}><Plus size={17} /> Create First Entry</button>
      </div>
    </div>
  );
}

function AwarenessWidget({ articles, openEducation }: { articles: Article[]; openEducation: () => void }) {
  const fallbackTips = [
    'Drink fluids consistently through the day so urine stays pale yellow unless your clinician has given fluid restrictions.',
    'Seek care quickly for fever, back pain, pregnancy, kidney disease, or blood in urine.',
    'Track symptoms over time. Patterns in pain, urine color, and temperature are easier to discuss with a clinician.'
  ];
  const source = articles.length > 0 ? articles : fallbackTips.map((tip, index) => ({
    id: String(index),
    title: index === 0 ? 'Prevention tip' : 'Awareness tip',
    category: 'Education',
    content: tip,
    published: true,
    createdAt: '',
    updatedAt: ''
  }));
  const index = Math.floor(Date.now() / 30000) % source.length;
  const tip = source[index];
  return (
    <div className="panel p-5">
      <div className="flex flex-col justify-between gap-4 sm:flex-row sm:items-start">
        <div>
          <p className="label">UTI Awareness</p>
          <h2 className="mt-2 text-lg font-bold">{tip.title}</h2>
          <p className="mt-2 line-clamp-3 whitespace-pre-line text-sm leading-6 text-slate-600">{tip.content}</p>
        </div>
        <button className="btn-quiet shrink-0" onClick={openEducation}><BookOpen size={17} /> Education</button>
      </div>
    </div>
  );
}

function ActiveAlertMetric() {
  const { data = [], isLoading, error } = useQuery({ queryKey: ['alerts'], queryFn: () => api<Alert[]>('/api/alerts'), retry: false });
  if (isLoading) return <MetricSkeleton />;
  if (error) return <MetricCard label="Active Alerts" value="--" detail="Could not load alerts" icon={<AlertTriangle size={20} />} />;
  const activeCount = data.filter((alert) => alert.status === 'ACTIVE').length;
  return <MetricCard label="Active Alerts" value={`${activeCount}`} detail={activeCount === 0 ? 'No active warning signs' : 'Open clinical signals'} icon={<AlertTriangle size={20} />} />;
}

function ActiveAlertsPanel() {
  const { data = [], isLoading, error } = useQuery({ queryKey: ['alerts'], queryFn: () => api<Alert[]>('/api/alerts'), retry: false });
  const active = data.filter((alert) => alert.status === 'ACTIVE');
  return (
    <div className="panel p-5">
      <h2 className="text-lg font-bold">Active Alerts</h2>
      <div className="mt-4 space-y-3">
        {isLoading && <AlertSkeleton />}
        {error && <StatusInline state="error" text={error.message} />}
        {!isLoading && !error && active.length === 0 && (
          <div className="rounded-md border border-emerald-200 bg-emerald-50 p-4 text-sm text-emerald-800">
            <p className="font-bold">No active alerts right now</p>
            <p className="mt-1">Your latest entries have not triggered any configured warning rules.</p>
          </div>
        )}
        {!isLoading && !error && active.map((alert) => <AlertRow key={alert.alertId} alert={alert} />)}
      </div>
    </div>
  );
}

function OnboardingPanel({
  openProfile,
  openRisk,
  openMonitoring,
  profileDone,
  riskDone,
  issue
}: {
  openProfile: () => void;
  openRisk: () => void;
  openMonitoring: () => void;
  profileDone: boolean;
  riskDone: boolean;
  issue?: string;
}) {
  const steps = [
    {
      label: 'Health profile',
      text: 'Add age, body metrics, daily water goal, and risk factors.',
      done: profileDone,
      action: openProfile,
      icon: <Stethoscope size={18} />
    },
    {
      label: 'Risk assessment',
      text: 'Complete the symptom checklist so the dashboard has a baseline.',
      done: riskDone,
      action: openRisk,
      icon: <ShieldCheck size={18} />
    },
    {
      label: 'Daily monitoring',
      text: 'Submit the first daily health entry after onboarding.',
      done: false,
      action: openMonitoring,
      icon: <Plus size={18} />
    }
  ];

  return (
    <div className="panel overflow-hidden">
      <div className="border-b border-slate-200 bg-mint/60 px-5 py-4">
        <h2 className="text-lg font-bold">Finish onboarding to unlock your dashboard</h2>
        <p className="mt-1 text-sm text-slate-600">Start with the profile, then complete the risk assessment. You can do both from here.</p>
        {issue && <p className="mt-2 text-xs font-semibold text-red-700">Dashboard data is not ready yet: {issue}</p>}
      </div>
      <div className="grid gap-3 p-5 md:grid-cols-3">
        {steps.map((step) => (
          <button key={step.label} className="rounded-lg border border-slate-200 bg-white p-4 text-left transition hover:border-clinic hover:shadow-sm" onClick={step.action}>
            <div className="flex items-center justify-between">
              <span className="flex items-center gap-2 font-bold text-ink">{step.icon} {step.label}</span>
              <span className={`chip ${step.done ? 'bg-emerald-50 text-emerald-700' : 'bg-slate-100 text-slate-500'}`}>{step.done ? 'Done' : 'Start'}</span>
            </div>
            <p className="mt-2 text-sm text-slate-600">{step.text}</p>
          </button>
        ))}
      </div>
    </div>
  );
}

function TrackingView({ openProfile }: { openProfile: () => void }) {
  const { data: profile } = useQuery({ queryKey: ['profile'], queryFn: () => api<Profile>('/api/profile'), retry: false });
  const { data: latestRisk } = useQuery({ queryKey: ['risk'], queryFn: () => api<{ score: number; riskLevel: string }>('/api/risk-assessment/latest'), retry: false });
  const onboardingComplete = Boolean(profile && latestRisk);

  return (
    <section className="space-y-6">
      <Header title="Tracking" />
      {!onboardingComplete && (
        <div className="panel border-clinic/20 bg-mint/50 p-5">
          <h2 className="text-lg font-bold">Complete onboarding first</h2>
          <p className="mt-1 text-sm text-slate-600">Create your health profile, then save the risk assessment below. Daily monitoring opens once those baseline steps are complete.</p>
          {!profile && <button className="btn-primary mt-4" onClick={openProfile}><Stethoscope size={17} /> Create Profile</button>}
        </div>
      )}
      <div className="panel p-5">
        <div className="grid gap-4 md:grid-cols-3">
          <div className="rounded-md border border-slate-200 bg-slate-50 p-4">
            <p className="font-bold">Baseline</p>
            <p className="mt-1 text-sm text-slate-600">Use the symptom checklist when onboarding or when your symptoms change.</p>
          </div>
          <div className="rounded-md border border-slate-200 bg-slate-50 p-4">
            <p className="font-bold">Daily Entry</p>
            <p className="mt-1 text-sm text-slate-600">Log hydration, pain, urine color, temperature, and medication status.</p>
          </div>
          <div className="rounded-md border border-slate-200 bg-slate-50 p-4">
            <p className="font-bold">Dashboard</p>
            <p className="mt-1 text-sm text-slate-600">Saved entries update risk, trends, alerts, and hydration progress.</p>
          </div>
        </div>
      </div>
      <RiskAssessmentView embedded />
      {onboardingComplete ? (
        <MonitoringView embedded />
      ) : (
        <EmptyPanel
          title="Daily monitoring will unlock after onboarding"
          text="This keeps dashboard calculations clear: profile data sets your hydration goal, and risk assessment gives the first baseline score."
        />
      )}
      <MonitoringHistoryView />
    </section>
  );
}

function MonitoringView({ embedded = false }: { embedded?: boolean }) {
  const queryClient = useQueryClient();
  const { data: parameters = [], isLoading: parametersLoading, error: parametersError } = useQuery({ queryKey: ['parameters'], queryFn: () => api<ParameterDefinition[]>('/api/parameters') });
  const [values, setValues] = useState<Record<string, string>>({});
  const [savedSession, setSavedSession] = useState<{ riskScore: number; riskLevel: string; alerts: Alert[] } | null>(null);
  const mutation = useMutation({
    mutationFn: () => api<{ riskScore: number; riskLevel: string; alerts: Alert[] }>('/api/monitoring', {
      method: 'POST',
      body: JSON.stringify({
        parameters: parameters.map((parameter) => ({
          parameterId: parameter.id,
          value: values[parameter.id] ?? defaultParameterValue(parameter)
        }))
      })
    }),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['dashboard'] });
      queryClient.invalidateQueries({ queryKey: ['history'] });
      setValues({});
      setSavedSession(null);
    },
    onSettled: (data) => {
      if (data) setSavedSession(data);
    }
  });

  return (
    <section className="space-y-6">
      {!embedded && <Header title="Daily Monitoring" />}
      {embedded && <h2 className="text-xl font-bold">Daily Monitoring</h2>}
      {parametersLoading && <StatusPanel state="loading" title="Loading monitoring parameters" text="Preparing the daily health form." />}
      {parametersError && <StatusPanel state="error" title="Could not load parameters" text={parametersError.message} />}
      {savedSession && (
        <StatusPanel
          state="success"
          title="Monitoring entry saved"
          text={`Daily risk score is ${savedSession.riskScore} (${savedSession.riskLevel}). ${savedSession.alerts.length} alert${savedSession.alerts.length === 1 ? '' : 's'} generated.`}
        />
      )}
      <form className="panel grid gap-4 p-5 md:grid-cols-2" onSubmit={(event) => {
        event.preventDefault();
        mutation.mutate();
      }}>
        {parameters.map((parameter) => (
          <div key={parameter.id}>
            <label className="label" htmlFor={parameter.id}>{parameterLabel(parameter)}</label>
            {parameter.dataType === 'BOOLEAN' ? (
              <select id={parameter.id} className="field mt-1" value={values[parameter.id] ?? 'false'} onChange={(event) => setValues((current) => ({ ...current, [parameter.id]: event.target.value }))}>
                <option value="true">Yes</option>
                <option value="false">No</option>
              </select>
            ) : parameter.dataType === 'ENUM' ? (
              <select id={parameter.id} className="field mt-1" value={values[parameter.id] ?? 'Clear'} onChange={(event) => setValues((current) => ({ ...current, [parameter.id]: event.target.value }))}>
                <option>Clear</option>
                <option>Cloudy</option>
                <option>Dark Yellow</option>
                <option>Pale Yellow</option>
              </select>
            ) : (
              <input id={parameter.id} className="field mt-1" type="number" step="0.1" value={values[parameter.id] ?? ''} onChange={(event) => setValues((current) => ({ ...current, [parameter.id]: event.target.value }))} required />
            )}
          </div>
        ))}
        <div className="md:col-span-2">
          {mutation.error && <StatusInline state="error" text={mutation.error.message} />}
          <button className="btn-primary" disabled={mutation.isPending || parameters.length === 0}><Plus size={17} /> {mutation.isPending ? 'Saving...' : 'Submit Entry'}</button>
        </div>
      </form>
    </section>
  );
}

function ProfileView({ openTracking }: { openTracking: () => void }) {
  const queryClient = useQueryClient();
  const { data: conditions = [], isLoading: conditionsLoading, error: conditionsError } = useQuery({ queryKey: ['conditions'], queryFn: () => api<Condition[]>('/api/profile/conditions') });
  const { data: profile, isLoading: profileLoading, error: profileError } = useQuery({ queryKey: ['profile'], queryFn: () => api<Profile>('/api/profile'), retry: false });
  const [lastSavedProfile, setLastSavedProfile] = useState<Profile | null>(null);
  const [form, setForm] = useState({
    age: '',
    gender: 'FEMALE',
    heightCm: '',
    weightKg: '',
    dailyWaterGoalMl: '2500',
    conditionIds: [] as string[]
  });

  useEffect(() => {
    if (profile) {
      setForm({
        age: String(profile.age),
        gender: profile.gender,
        heightCm: String(profile.heightCm),
        weightKg: String(profile.weightKg),
        dailyWaterGoalMl: String(profile.dailyWaterGoalMl),
        conditionIds: profile.conditions.map((condition) => condition.id)
      });
    }
  }, [profile]);

  const mutation = useMutation({
    mutationFn: () => api(profile ? '/api/profile' : '/api/profile', {
      method: profile ? 'PUT' : 'POST',
      body: JSON.stringify({
        age: Number(form.age),
        gender: form.gender,
        heightCm: Number(form.heightCm),
        weightKg: Number(form.weightKg),
        dailyWaterGoalMl: Number(form.dailyWaterGoalMl),
        conditionIds: form.conditionIds
      })
    }),
    onSuccess: async () => {
      const refreshed = await queryClient.fetchQuery({ queryKey: ['profile'], queryFn: () => api<Profile>('/api/profile') });
      setLastSavedProfile(refreshed);
      queryClient.invalidateQueries({ queryKey: ['dashboard'] });
    }
  });

  return (
    <section className="space-y-6">
      <Header title="Health Profile" />
      {profileLoading && <StatusPanel state="loading" title="Loading saved profile" text="Checking whether this account already has a health profile." />}
      {profileError && !profile && <StatusPanel state="normal" title="Create your health profile" text="This account does not have a saved profile yet. Fill the form below and save it once." />}
      {conditionsError && <StatusPanel state="error" title="Could not load risk factors" text={conditionsError.message} />}
      {(lastSavedProfile || profile) && (
        <SavedProfileSummary profile={lastSavedProfile ?? profile!} justSaved={Boolean(lastSavedProfile)} openTracking={openTracking} />
      )}
      <form className="panel grid gap-4 p-5 md:grid-cols-2" onSubmit={(event) => {
        event.preventDefault();
        mutation.mutate();
      }}>
        <Field label="Age" value={form.age} onChange={(value) => setForm({ ...form, age: value })} type="number" />
        <div>
          <label className="label">Gender</label>
          <select className="field mt-1" value={form.gender} onChange={(event) => setForm({ ...form, gender: event.target.value })}>
            <option>FEMALE</option>
            <option>MALE</option>
            <option>OTHER</option>
          </select>
        </div>
        <Field label="Height (cm)" value={form.heightCm} onChange={(value) => setForm({ ...form, heightCm: value })} type="number" />
        <Field label="Weight (kg)" value={form.weightKg} onChange={(value) => setForm({ ...form, weightKg: value })} type="number" />
        <Field label="Daily Water Goal (ml)" value={form.dailyWaterGoalMl} onChange={(value) => setForm({ ...form, dailyWaterGoalMl: value })} type="number" />
        <div>
          <p className="label">Risk Factors</p>
          <div className="mt-2 grid grid-cols-1 gap-2 sm:grid-cols-2">
            {conditionsLoading && <p className="text-sm text-slate-500">Loading risk factors...</p>}
            {conditions.map((condition) => (
              <label key={condition.id} className="flex items-center gap-2 rounded-md border border-slate-200 bg-white px-3 py-2 text-sm">
                <input
                  type="checkbox"
                  checked={form.conditionIds.includes(condition.id)}
                  onChange={(event) => {
                    const conditionIds = event.target.checked
                      ? [...form.conditionIds, condition.id]
                      : form.conditionIds.filter((id) => id !== condition.id);
                    setForm({ ...form, conditionIds });
                  }}
                />
                {condition.name}
              </label>
            ))}
          </div>
        </div>
        <div className="md:col-span-2">
          {mutation.error && <StatusInline state="error" text={mutation.error.message} />}
          <button className="btn-primary" disabled={mutation.isPending}><Save size={17} /> {mutation.isPending ? 'Saving...' : profile ? 'Update Profile' : 'Save Profile'}</button>
        </div>
      </form>
    </section>
  );
}

function RiskAssessmentView({ embedded = false }: { embedded?: boolean }) {
  const queryClient = useQueryClient();
  const symptoms = [
    ['burningUrination', 'Burning urination', 'Burning, stinging, or discomfort while urinating'],
    ['frequentUrination', 'Frequent urination', 'Needing to urinate more often than usual'],
    ['cloudyUrine', 'Cloudy urine', 'Urine appears cloudy or unusually murky'],
    ['bloodInUrine', 'Blood in urine', 'Pink, red, brown, or visibly bloody urine'],
    ['fever', 'Fever', 'Temperature elevation or chills with urinary symptoms'],
    ['backPain', 'Back pain', 'Pain around the lower back, side, or flank area']
  ] as const;
  const [answers, setAnswers] = useState<Record<string, boolean>>({});
  const [savedRisk, setSavedRisk] = useState<{ score: number; riskLevel: string } | null>(null);
  const { data: latest, isLoading: latestLoading, error: latestError } = useQuery({ queryKey: ['risk'], queryFn: () => api<{ score: number; riskLevel: string }>('/api/risk-assessment/latest'), retry: false });
  const mutation = useMutation({
    mutationFn: () => api<{ score: number; riskLevel: string }>('/api/risk-assessment', { method: 'POST', body: JSON.stringify(answers) }),
    onSuccess: (result) => {
      setSavedRisk(result);
      queryClient.invalidateQueries({ queryKey: ['risk'] });
      queryClient.invalidateQueries({ queryKey: ['dashboard'] });
    }
  });

  return (
    <section className="space-y-6">
      {!embedded && <Header title="Risk Assessment" />}
      {embedded && <h2 className="text-xl font-bold">Risk Assessment</h2>}
      {latestLoading && <StatusPanel state="loading" title="Loading latest assessment" text="Checking for your saved baseline risk score." />}
      {latestError && !latest && <StatusPanel state="normal" title="No saved assessment yet" text="Select any current symptoms and save your first assessment." />}
      {savedRisk && <StatusPanel state="success" title="Risk assessment saved" text={`Your baseline score is ${savedRisk.score}, classified as ${savedRisk.riskLevel}.`} />}
      {latest && <div className="panel flex items-center justify-between p-4"><span className="text-sm text-slate-600">Latest score</span><span className={`chip ${riskTone[latest.riskLevel]}`}>{latest.score} / {latest.riskLevel}</span></div>}
      <form className="panel p-5" onSubmit={(event) => {
        event.preventDefault();
        mutation.mutate();
      }}>
        <div className="grid gap-3 md:grid-cols-2">
          {symptoms.map(([key, label, description]) => {
            const selected = Boolean(answers[key]);
            return (
              <button
                key={key}
                type="button"
                className={`rounded-lg border p-4 text-left transition ${selected ? 'border-clinic bg-mint shadow-sm' : 'border-slate-200 bg-white hover:border-clinic/60 hover:bg-slate-50'}`}
                onClick={() => setAnswers({ ...answers, [key]: !selected })}
                aria-pressed={selected}
              >
                <div className="flex items-start justify-between gap-3">
                  <div>
                    <p className="font-bold text-ink">{label}</p>
                    <p className="mt-1 text-sm leading-5 text-slate-600">{description}</p>
                  </div>
                  <span className={`mt-1 flex h-6 w-6 shrink-0 items-center justify-center rounded-full border ${selected ? 'border-clinic bg-clinic text-white' : 'border-slate-300 text-transparent'}`}>
                    <CheckCircle size={16} />
                  </span>
                </div>
              </button>
            );
          })}
        </div>
        {mutation.error && <div className="mt-4"><StatusInline state="error" text={mutation.error.message} /></div>}
        <button className="btn-primary mt-5" disabled={mutation.isPending}><ShieldCheck size={17} /> {mutation.isPending ? 'Saving...' : 'Save Assessment'}</button>
      </form>
    </section>
  );
}

function EducationView() {
  const { data: articles = [], isLoading, error } = useQuery({ queryKey: ['articles'], queryFn: () => api<Article[]>('/api/articles'), retry: false });
  return (
    <section className="space-y-6">
      <Header title="Education" />
      {isLoading && <ArticleSkeleton />}
      {error && <StatusPanel state="error" title="Could not load educational tips" text={error.message} />}
      {!isLoading && !error && articles.length === 0 && <StatusPanel state="normal" title="No published tips yet" text="Published articles will appear here." />}
      {!isLoading && !error && articles.length > 0 && <ArticleList articles={articles} expanded />}
    </section>
  );
}

function HistoryPage() {
  return (
    <section className="space-y-6">
      <Header title="Monitoring History" />
      <MonitoringHistoryView />
    </section>
  );
}

function MonitoringHistoryView() {
  const [page, setPage] = useState(0);
  const pageSize = 20;
  const { data = [], isLoading, error } = useQuery({
    queryKey: ['history', page],
    queryFn: () => api<HistorySession[]>(`/api/monitoring/history?page=${page}&size=${pageSize}`),
    retry: false
  });

  return (
    <section className="panel p-5">
      <div className="flex flex-col justify-between gap-3 sm:flex-row sm:items-center">
        <div>
          <h2 className="text-xl font-bold">Monitoring History</h2>
          <p className="text-sm text-slate-500">20 records per page, newest first.</p>
        </div>
        <div className="flex gap-2">
          <button className="btn-quiet" disabled={page === 0 || isLoading} onClick={() => setPage((current) => Math.max(current - 1, 0))}>Previous</button>
          <button className="btn-quiet" disabled={data.length < pageSize || isLoading} onClick={() => setPage((current) => current + 1)}>Next</button>
        </div>
      </div>
      <div className="mt-4 space-y-3">
        {isLoading && <HistorySkeleton />}
        {error && <StatusInline state="error" text={error.message} />}
        {!isLoading && !error && data.length === 0 && (
          <EmptyPanel
            title="No monitoring history yet"
            text="Daily entries will appear here after you submit hydration, pain, urine color, temperature, and medication details."
          />
        )}
        {!isLoading && !error && data.map((session) => (
          <div key={session.sessionId} className="rounded-md border border-slate-200 bg-white p-3">
            <div className="flex flex-col justify-between gap-2 sm:flex-row sm:items-center">
              <span className="text-sm font-semibold">{new Date(session.createdAt).toLocaleString()}</span>
              <span className={`chip ${riskTone[session.riskLevel]}`}>{session.riskScore} / {session.riskLevel}</span>
            </div>
            <p className="mt-2 text-xs leading-5 text-slate-500">{session.parameters.map((parameter) => `${parameter.name}: ${parameter.value}`).join(' | ')}</p>
          </div>
        ))}
      </div>
    </section>
  );
}

function AdminView() {
  const queryClient = useQueryClient();
  const { data: parameters = [] } = useQuery({ queryKey: ['parameters'], queryFn: () => api<ParameterDefinition[]>('/api/parameters') });
  const [article, setArticle] = useState({ title: '', category: 'Symptoms', content: '', published: true });
  const [rule, setRule] = useState({ parameterId: '', operator: 'GT', thresholdValue: '', severity: 'HIGH', message: '', recommendation: '' });
  const articleMutation = useMutation({
    mutationFn: () => api('/api/admin/articles', { method: 'POST', body: JSON.stringify(article) }),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['articles'] });
      setArticle({ title: '', category: 'Symptoms', content: '', published: true });
    }
  });
  const ruleMutation = useMutation({
    mutationFn: () => api('/api/admin/rules', { method: 'POST', body: JSON.stringify({ ...rule, parameterId: rule.parameterId || parameters[0]?.id }) }),
    onSuccess: () => setRule({ parameterId: '', operator: 'GT', thresholdValue: '', severity: 'HIGH', message: '', recommendation: '' })
  });

  return (
    <section className="space-y-6">
      <Header title="Admin" />
      <div className="grid gap-5 lg:grid-cols-2">
        <form className="panel space-y-4 p-5" onSubmit={(event) => {
          event.preventDefault();
          articleMutation.mutate();
        }}>
          <h2 className="text-lg font-bold">Article</h2>
          <Field label="Title" value={article.title} onChange={(title) => setArticle({ ...article, title })} />
          <Field label="Category" value={article.category} onChange={(category) => setArticle({ ...article, category })} />
          <div>
            <label className="label">Content</label>
            <textarea className="field mt-1 min-h-32" value={article.content} onChange={(event) => setArticle({ ...article, content: event.target.value })} />
          </div>
          <label className="flex items-center gap-2 text-sm font-semibold">
            <input type="checkbox" checked={article.published} onChange={(event) => setArticle({ ...article, published: event.target.checked })} /> Published
          </label>
          <button className="btn-primary"><FileText size={17} /> Create Article</button>
        </form>

        <form className="panel space-y-4 p-5" onSubmit={(event) => {
          event.preventDefault();
          ruleMutation.mutate();
        }}>
          <h2 className="text-lg font-bold">Alert Rule</h2>
          <div>
            <label className="label">Parameter</label>
            <select className="field mt-1" value={rule.parameterId || parameters[0]?.id || ''} onChange={(event) => setRule({ ...rule, parameterId: event.target.value })}>
              {parameters.map((parameter) => <option key={parameter.id} value={parameter.id}>{parameter.name}</option>)}
            </select>
          </div>
          <div className="grid grid-cols-2 gap-3">
            <Field label="Operator" value={rule.operator} onChange={(operator) => setRule({ ...rule, operator })} />
            <Field label="Threshold" value={rule.thresholdValue} onChange={(thresholdValue) => setRule({ ...rule, thresholdValue })} />
          </div>
          <Field label="Severity" value={rule.severity} onChange={(severity) => setRule({ ...rule, severity })} />
          <Field label="Message" value={rule.message} onChange={(message) => setRule({ ...rule, message })} />
          <Field label="Recommendation" value={rule.recommendation} onChange={(recommendation) => setRule({ ...rule, recommendation })} />
          <button className="btn-primary"><SlidersHorizontal size={17} /> Create Rule</button>
        </form>
      </div>
    </section>
  );
}

function HistoryPreview() {
  const { data = [] } = useQuery({ queryKey: ['history'], queryFn: () => api<HistorySession[]>('/api/monitoring/history?page=0&size=5'), retry: false });
  return (
    <div className="panel p-5">
      <h2 className="text-lg font-bold">Recent Sessions</h2>
      <div className="mt-4 space-y-3">
        {data.length === 0 && <p className="text-sm text-slate-500">No monitoring history.</p>}
        {data.map((session) => (
          <div key={session.sessionId} className="rounded-md border border-slate-200 p-3">
            <div className="flex items-center justify-between">
              <span className="text-sm font-semibold">{new Date(session.createdAt).toLocaleString()}</span>
              <span className={`chip ${riskTone[session.riskLevel]}`}>{session.riskScore} / {session.riskLevel}</span>
            </div>
            <p className="mt-2 text-xs text-slate-500">{session.parameters.map((parameter) => `${parameter.name}: ${parameter.value}`).join(' | ')}</p>
          </div>
        ))}
      </div>
    </div>
  );
}

function ArticleList({ articles, expanded = false }: { articles: Article[]; expanded?: boolean }) {
  return (
    <div className="panel p-5">
      <h2 className="text-lg font-bold">Educational Tips</h2>
      <div className="mt-4 grid gap-3">
        {articles.map((article) => (
          <article key={article.id} className="rounded-md border border-slate-200 bg-white p-4">
            <div className="flex items-center justify-between gap-3">
              <h3 className="font-bold">{article.title}</h3>
              <span className="chip bg-mint text-clinic">{article.category}</span>
            </div>
            <p className={`mt-2 whitespace-pre-line text-sm leading-6 text-slate-600 ${expanded ? '' : 'line-clamp-2'}`}>{article.content}</p>
          </article>
        ))}
      </div>
    </div>
  );
}

function SavedProfileSummary({ profile, justSaved, openTracking }: { profile: Profile; justSaved: boolean; openTracking: () => void }) {
  return (
    <div className="panel p-5">
      <div className="flex flex-col justify-between gap-3 sm:flex-row sm:items-center">
        <div>
          <h2 className="text-lg font-bold">{justSaved ? 'Profile saved successfully' : 'Saved profile'}</h2>
          <p className="text-sm text-slate-500">This information is persisted and will be used by dashboard calculations.</p>
        </div>
        <span className="chip bg-emerald-50 text-emerald-700">Saved</span>
      </div>
      <div className="mt-4 grid gap-3 sm:grid-cols-5">
        <SummaryItem label="Age" value={String(profile.age)} />
        <SummaryItem label="Gender" value={profile.gender} />
        <SummaryItem label="Height" value={`${profile.heightCm} cm`} />
        <SummaryItem label="Weight" value={`${profile.weightKg} kg`} />
        <SummaryItem label="Water Goal" value={`${profile.dailyWaterGoalMl} ml`} />
      </div>
      <p className="mt-3 text-sm text-slate-600">
        Risk factors: {profile.conditions.length ? profile.conditions.map((condition) => condition.name).join(', ') : 'None selected'}
      </p>
      <button className="btn-primary mt-4" onClick={openTracking}><ShieldCheck size={17} /> Continue to Risk Assessment</button>
    </div>
  );
}

function SummaryItem({ label, value }: { label: string; value: string }) {
  return (
    <div className="rounded-md border border-slate-200 bg-slate-50 px-3 py-2">
      <p className="text-xs font-semibold uppercase text-slate-500">{label}</p>
      <p className="mt-1 font-bold">{value}</p>
    </div>
  );
}

function StatusPanel({ state, title, text }: { state: 'normal' | 'loading' | 'success' | 'error'; title: string; text: string }) {
  const tone = {
    normal: 'border-slate-200 bg-white text-slate-600',
    loading: 'border-slate-200 bg-slate-50 text-slate-600',
    success: 'border-emerald-200 bg-emerald-50 text-emerald-800',
    error: 'border-red-200 bg-red-50 text-red-800'
  }[state];
  return (
    <div className={`rounded-lg border px-4 py-3 ${tone}`}>
      <p className="font-bold text-ink">{title}</p>
      <p className="mt-1 text-sm">{text}</p>
    </div>
  );
}

function StatusInline({ state, text }: { state: 'success' | 'error'; text: string }) {
  return (
    <p className={`mb-3 text-sm font-semibold ${state === 'success' ? 'text-clinic' : 'text-red-700'}`}>{text}</p>
  );
}

function AlertRow({ alert }: { alert: Alert }) {
  return (
    <div className="rounded-md border border-slate-200 p-3">
      <div className="flex items-start gap-3">
        <AlertTriangle className="mt-0.5 text-pulse" size={18} />
        <div>
          <p className="text-sm font-bold">{alert.message}</p>
          {alert.recommendation && <p className="mt-1 text-sm text-slate-600">{alert.recommendation}</p>}
          <span className="mt-2 inline-block text-xs font-semibold text-slate-500">{alert.severity}</span>
        </div>
      </div>
    </div>
  );
}

function MetricCard({ label, value, detail, tone, icon }: { label: string; value: string; detail: string; tone?: string; icon?: React.ReactNode }) {
  return (
    <div className="panel p-4">
      <div className="flex items-center justify-between">
        <p className="label">{label}</p>
        {icon && <span className="text-clinic">{icon}</span>}
      </div>
      <p className="mt-3 text-3xl font-bold">{value}</p>
      <span className={`mt-3 inline-block ${tone ? `chip ${tone}` : 'text-sm text-slate-500'}`}>{detail}</span>
    </div>
  );
}

function Field({ label, value, onChange, type = 'text' }: { label: string; value: string; onChange: (value: string) => void; type?: string }) {
  return (
    <div>
      <label className="label">{label}</label>
      <input className="field mt-1" type={type} value={value} onChange={(event) => onChange(event.target.value)} required />
    </div>
  );
}

function Header({ title, action }: { title: string; action?: React.ReactNode }) {
  return (
    <div className="flex flex-col justify-between gap-3 sm:flex-row sm:items-center">
      <div>
        <h1 className="text-2xl font-bold text-ink">{title}</h1>
        <p className="text-sm text-slate-500">{new Date().toLocaleDateString(undefined, { weekday: 'long', month: 'long', day: 'numeric' })}</p>
      </div>
      {action}
    </div>
  );
}

function Loading({ title }: { title: string }) {
  return <section className="panel p-6"><h1 className="text-xl font-bold">{title}</h1><p className="mt-2 text-sm text-slate-500">Loading...</p></section>;
}

function EmptyState({ title, text }: { title: string; text: string }) {
  return <section className="panel p-6"><h1 className="text-xl font-bold">{title}</h1><p className="mt-2 text-sm text-slate-500">{text}</p></section>;
}

function EmptyPanel({ title, text, action }: { title: string; text: string; action?: React.ReactNode }) {
  return (
    <div className="mt-4 rounded-md border border-dashed border-slate-300 bg-slate-50 p-5">
      <p className="font-bold text-ink">{title}</p>
      <p className="mt-1 text-sm leading-6 text-slate-600">{text}</p>
      {action && <div className="mt-4">{action}</div>}
    </div>
  );
}

function RiskBadge({ level }: { level: string }) {
  return <span className={`chip ${riskTone[level] ?? 'bg-slate-100 text-slate-700'}`}>{level}</span>;
}

function SkeletonBlock({ className = '' }: { className?: string }) {
  return <div className={`animate-pulse rounded-md bg-slate-200/80 ${className}`} />;
}

function MetricSkeleton() {
  return (
    <div className="panel p-4">
      <SkeletonBlock className="h-4 w-28" />
      <SkeletonBlock className="mt-4 h-9 w-20" />
      <SkeletonBlock className="mt-4 h-5 w-32" />
    </div>
  );
}

function DashboardSkeleton() {
  return (
    <section className="space-y-6">
      <Header title="Dashboard" />
      <div className="grid gap-4 md:grid-cols-4">
        <MetricSkeleton />
        <MetricSkeleton />
        <MetricSkeleton />
        <MetricSkeleton />
      </div>
      <div className="grid gap-5 xl:grid-cols-[1.5fr_1fr]">
        <div className="panel p-5">
          <SkeletonBlock className="h-5 w-32" />
          <SkeletonBlock className="mt-4 h-72" />
        </div>
        <div className="panel p-5">
          <SkeletonBlock className="h-5 w-28" />
          <AlertSkeleton />
        </div>
      </div>
    </section>
  );
}

function AlertSkeleton() {
  return (
    <div className="mt-4 space-y-3">
      <SkeletonBlock className="h-16" />
      <SkeletonBlock className="h-16" />
    </div>
  );
}

function HistorySkeleton() {
  return (
    <>
      <SkeletonBlock className="h-20" />
      <SkeletonBlock className="h-20" />
      <SkeletonBlock className="h-20" />
    </>
  );
}

function ArticleSkeleton() {
  return (
    <div className="panel p-5">
      <SkeletonBlock className="h-5 w-40" />
      <div className="mt-4 grid gap-3">
        <SkeletonBlock className="h-32" />
        <SkeletonBlock className="h-32" />
        <SkeletonBlock className="h-32" />
      </div>
    </div>
  );
}

function defaultParameterValue(parameter: ParameterDefinition) {
  if (parameter.dataType === 'BOOLEAN') return 'false';
  if (parameter.dataType === 'ENUM') return 'Clear';
  return '0';
}

function parameterLabel(parameter: ParameterDefinition) {
  if (parameter.name === 'Pain Level') {
    return 'Pain Level - urinary, lower abdominal, or back pain (0-10)';
  }
  return `${parameter.name}${parameter.unit ? ` (${parameter.unit})` : ''}`;
}
