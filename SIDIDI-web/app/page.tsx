'use client';

import {
  Activity,
  BarChart3,
  BookOpen,
  CalendarDays,
  ChevronRight,
  ClipboardList,
  Download,
  HeartPulse,
  LayoutDashboard,
  LoaderCircle,
  LogOut,
  Menu,
  RefreshCw,
  Search,
  ShieldCheck,
  UserCheck,
  UserX,
  Users,
  X,
} from 'lucide-react';
import { onAuthStateChanged, signInWithEmailAndPassword, signOut } from 'firebase/auth';
import { useCallback, useEffect, useState } from 'react';
import {
  CartesianGrid,
  Line,
  LineChart,
  ResponsiveContainer,
  Tooltip,
  XAxis,
  YAxis,
} from 'recharts';
import { ContentManager } from '@/components/admin/ContentManager';
import { PaginationControls } from '@/components/admin/PaginationControls';
import { auth } from '@/services/firebase';
import {
  downloadExport,
  getActivities,
  getAdminSummary,
  getContent,
  getRespondentDetail,
  getRespondents,
  getStatistics,
  loginBackend,
  recalculateCompliance,
  updateUserAccess,
  type Activity as ActivityItem,
  type AdminSummary,
  type ContentData,
  type DateRange,
  type Pagination,
  type Respondent,
  type RespondentDetail,
  type Statistics,
  type UserProfile,
} from '@/services/adminApi';

type View = 'overview' | 'respondents' | 'statistics' | 'activities' | 'content';
const navigation: Array<{ id: View; label: string; icon: typeof LayoutDashboard }> = [
  { id: 'overview', label: 'Ringkasan', icon: LayoutDashboard },
  { id: 'respondents', label: 'Responden', icon: Users },
  { id: 'statistics', label: 'Statistik', icon: BarChart3 },
  { id: 'activities', label: 'Aktivitas', icon: ClipboardList },
  { id: 'content', label: 'Konten', icon: BookOpen },
];
const emptyContent: ContentData = { foods: [], recipes: [], recommendations: [], educations: [] };
const emptyPagination: Pagination = { page: 1, limit: 10, total: 0, totalPages: 1 };

export default function AdminPage() {
  const [profile, setProfile] = useState<UserProfile | null>(null);
  const [token, setToken] = useState('');
  const [checking, setChecking] = useState(true);
  const [error, setError] = useState('');

  useEffect(() => {
    const fallback = window.setTimeout(() => setChecking(false), 2500);
    const unsubscribe = onAuthStateChanged(auth, async (user) => {
      window.clearTimeout(fallback);
      if (!user) {
        setProfile(null); setToken(''); setChecking(false); return;
      }
      try {
        const idToken = await user.getIdToken();
        const current = await Promise.race([
          loginBackend(idToken),
          new Promise<never>((_, reject) => window.setTimeout(() => reject(new Error('Verifikasi admin terlalu lama. Silakan masuk kembali.')), 7000)),
        ]);
        if (current.role !== 'admin' || !current.isActive) {
          await signOut(auth);
          throw new Error('Akun ini tidak memiliki akses admin SIDIDI.');
        }
        setToken(idToken); setProfile(current);
      } catch (reason) {
        setError(reason instanceof Error ? reason.message : 'Gagal memeriksa akun admin.');
      } finally {
        setChecking(false);
      }
    });
    return () => { window.clearTimeout(fallback); unsubscribe(); };
  }, []);

  if (checking) return <FullLoader label="Memeriksa akses admin..." />;
  if (!profile) return <LoginScreen error={error} onError={setError} />;
  return <AdminWorkspace profile={profile} token={token} />;
}

function LoginScreen({ error, onError }: { error: string; onError: (value: string) => void }) {
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [loading, setLoading] = useState(false);
  async function submit(event: React.FormEvent) {
    event.preventDefault(); setLoading(true); onError('');
    try { await signInWithEmailAndPassword(auth, email.trim(), password); }
    catch { onError('Email, password, atau akses admin tidak valid.'); }
    finally { setLoading(false); }
  }
  return <main className="login-shell">
    <section className="login-brand">
      <div className="brand-mark"><HeartPulse size={28} /></div>
      <p className="eyebrow">SIDIDI Research Console</p>
      <h1>Pantau penelitian hipertensi dengan tenang dan terukur.</h1>
      <p>Kelola responden, analitik penelitian, makanan, resep, dan edukasi dalam satu ruang kerja.</p>
      <div className="login-signal-grid">
        <div><Users size={20} /><strong>Responden</strong><span>Pantau partisipasi</span></div>
        <div><Activity size={20} /><strong>Analitik</strong><span>Temukan follow-up</span></div>
        <div><ShieldCheck size={20} /><strong>Aman</strong><span>Akses khusus admin</span></div>
      </div>
    </section>
    <section className="login-panel"><div className="login-form-wrap">
      <div className="mobile-brand"><HeartPulse size={22} /> SIDIDI</div>
      <p className="eyebrow">Portal Peneliti</p><h2>Masuk ke dashboard</h2>
      <p className="muted">Gunakan akun Firebase yang telah memiliki role admin.</p>
      <form onSubmit={submit}>
        <label>Email admin<input type="email" value={email} onChange={(e) => setEmail(e.target.value)} required /></label>
        <label>Password<input type="password" value={password} onChange={(e) => setPassword(e.target.value)} required /></label>
        {error && <p className="form-error">{error}</p>}
        <button className="primary-button wide" disabled={loading}>{loading ? <LoaderCircle className="spin" size={18} /> : <ShieldCheck size={18} />}{loading ? 'Memeriksa akses...' : 'Masuk sebagai Admin'}</button>
      </form>
    </div></section>
  </main>;
}

function AdminWorkspace({ profile, token }: { profile: UserProfile; token: string }) {
  const [view, setView] = useState<View>('overview');
  const [menuOpen, setMenuOpen] = useState(false);
  const [summary, setSummary] = useState<AdminSummary | null>(null);
  const [respondents, setRespondents] = useState<Respondent[]>([]);
  const [respondentsPagination, setRespondentsPagination] = useState<Pagination>(emptyPagination);
  const [statistics, setStatistics] = useState<Statistics | null>(null);
  const [activities, setActivities] = useState<ActivityItem[]>([]);
  const [activitiesPagination, setActivitiesPagination] = useState<Pagination>(emptyPagination);
  const [content, setContent] = useState<ContentData>(emptyContent);
  const [contentPagination, setContentPagination] = useState<Record<keyof ContentData, Pagination>>({
    foods: emptyPagination,
    recipes: emptyPagination,
    recommendations: emptyPagination,
    educations: emptyPagination,
  });
  const [range, setRange] = useState<DateRange>({});
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [message, setMessage] = useState('');

  const load = useCallback(async () => {
    setLoading(true); setError('');
    try {
      const [nextSummary, nextRespondents, nextStatistics, nextActivities, nextContent] = await Promise.all([
        getAdminSummary(token), getRespondents(token), getStatistics(token, range), getActivities(token, range), getContent(),
      ]);
      setSummary(nextSummary); setRespondents(nextRespondents.items); setRespondentsPagination(nextRespondents.pagination); setStatistics(nextStatistics);
      setActivities(nextActivities.items); setActivitiesPagination(nextActivities.pagination); setContent(nextContent.data); setContentPagination(nextContent.pagination);
    } catch (reason) {
      setError(reason instanceof Error ? reason.message : 'Gagal memuat dashboard.');
    } finally { setLoading(false); }
  }, [range, token]);

  const reloadContent = useCallback(async () => {
    const nextContent = await getContent();
    setContent(nextContent.data);
    setContentPagination(nextContent.pagination);
  }, []);
  // eslint-disable-next-line react-hooks/set-state-in-effect
  useEffect(() => { load(); }, [load]);

  async function calculate() {
    setMessage(''); setLoading(true);
    try {
      await recalculateCompliance(token, range);
      setMessage('Skor kepatuhan berhasil dihitung ulang.');
      await load();
    } catch (reason) {
      setError(reason instanceof Error ? reason.message : 'Gagal menghitung kepatuhan.');
      setLoading(false);
    }
  }

  return <main className="workspace">
    <aside className={`sidebar ${menuOpen ? 'open' : ''}`}>
      <div className="sidebar-brand"><div className="brand-mark small"><HeartPulse size={22} /></div><div><strong>SIDIDI</strong><span>Research Console</span></div></div>
      <button className="close-menu" onClick={() => setMenuOpen(false)} aria-label="Tutup menu"><X size={20} /></button>
      <nav>{navigation.map((item) => <button key={item.id} className={view === item.id ? 'active' : ''} onClick={() => { setView(item.id); setMenuOpen(false); }}><item.icon size={19} />{item.label}</button>)}</nav>
      <div className="sidebar-user"><span>{profile.fullName}</span><small>{profile.email}</small><button onClick={() => signOut(auth)}><LogOut size={17} /> Keluar</button></div>
    </aside>
    <section className="main-panel">
      <header className="topbar">
        <button className="menu-button" onClick={() => setMenuOpen(true)} aria-label="Buka menu"><Menu size={21} /></button>
        <div><p className="eyebrow">SIDIDI / {navigation.find((item) => item.id === view)?.label}</p><h1>{pageTitle(view)}</h1></div>
        <button className="secondary-button" onClick={() => downloadExport(token, range)}><Download size={17} /> Export CSV</button>
      </header>
      {error && <div className="error-banner">{error}<button onClick={load}>Coba lagi</button></div>}
      {message && <div className="success-banner">{message}</div>}
      {loading ? <FullLoader label="Memuat data penelitian..." compact /> : <div className="view-content">
        {view === 'overview' && <Overview summary={summary} statistics={statistics} activities={activities} onNavigate={setView} />}
        {view === 'respondents' && <RespondentsView token={token} initial={respondents} initialPagination={respondentsPagination} onChanged={load} />}
        {view === 'statistics' && <StatisticsView statistics={statistics} range={range} setRange={setRange} onCalculate={calculate} />}
        {view === 'activities' && <ActivitiesView token={token} activities={activities} initialPagination={activitiesPagination} range={range} setRange={setRange} />}
        {view === 'content' && <ContentManager token={token} initial={content} initialPagination={contentPagination} onReload={reloadContent} />}
      </div>}
    </section>
  </main>;
}

function Overview({ summary, statistics, activities, onNavigate }: { summary: AdminSummary | null; statistics: Statistics | null; activities: ActivityItem[]; onNavigate: (view: View) => void }) {
  const metrics = [
    ['Total responden', summary?.totalRespondents ?? 0, 'Terdaftar dalam penelitian', Users],
    ['Responden aktif', summary?.activeRespondents ?? 0, 'Status aktif saat ini', ShieldCheck],
    ['Perlu follow-up', statistics?.needsFollowUp ?? 0, 'Kepatuhan perlu perhatian', Activity],
    ['Rata-rata tekanan', `${summary?.averageSystolic ?? '-'} / ${summary?.averageDiastolic ?? '-'}`, 'mmHg dari seluruh catatan', HeartPulse],
  ] as const;
  return <>
    <div className="metric-grid">{metrics.map(([label, value, note, Icon]) => <article className="metric-card" key={label}><div><span>{label}</span><strong>{value}</strong><small>{note}</small></div><Icon size={22} /></article>)}</div>
    <div className="overview-grid">
      <section className="panel"><PanelHeader title="Ringkasan penelitian" note="Indikator utama backend production" /><div className="research-summary"><div><span>Kepatuhan rata-rata</span><strong>{statistics?.averageCompliance ?? 0}%</strong><div className="progress"><i style={{ width: `${statistics?.averageCompliance ?? 0}%` }} /></div></div><div><span>Asupan natrium rata-rata</span><strong>{statistics?.averageSodiumMg ?? 0} mg</strong><small>Dari catatan makanan</small></div><div><span>Total catatan makanan</span><strong>{summary?.totalFoodLogs ?? 0}</strong><small>Seluruh periode penelitian</small></div></div></section>
      <section className="panel"><PanelHeader title="Aktivitas terbaru" note="Input terakhir responden" action={() => onNavigate('activities')} /><ActivityList items={activities.slice(0, 5)} /></section>
    </div>
  </>;
}

function RespondentsView({ token, initial, initialPagination, onChanged }: { token: string; initial: Respondent[]; initialPagination: Pagination; onChanged: () => Promise<void> }) {
  const [items, setItems] = useState(initial);
  const [pagination, setPagination] = useState(initialPagination);
  const [search, setSearch] = useState('');
  const [status, setStatus] = useState('');
  const [detail, setDetail] = useState<RespondentDetail | null>(null);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');

  async function filter(nextSearch = search, nextStatus = status, nextPage = 1, nextLimit = pagination.limit) {
    setLoading(true); setError('');
    try {
      const result = await getRespondents(token, nextSearch, nextStatus, nextPage, nextLimit);
      setItems(result.items);
      setPagination(result.pagination);
    }
    catch (reason) { setError(reason instanceof Error ? reason.message : 'Gagal memuat responden.'); }
    finally { setLoading(false); }
  }
  async function open(uid: string) {
    setLoading(true); setError('');
    try { setDetail(await getRespondentDetail(token, uid)); }
    catch (reason) { setError(reason instanceof Error ? reason.message : 'Gagal memuat detail.'); }
    finally { setLoading(false); }
  }
  async function toggle(item: Respondent) {
    if (!window.confirm(`${item.isActive ? 'Nonaktifkan' : 'Aktifkan'} akun ${item.fullName}?`)) return;
    setLoading(true);
    try {
      await updateUserAccess(token, item.uid, { isActive: !item.isActive });
      await filter(search, status, pagination.page, pagination.limit); await onChanged();
    } catch (reason) { setError(reason instanceof Error ? reason.message : 'Gagal mengubah status.'); }
    finally { setLoading(false); }
  }
  return <>
    <section className="panel table-panel">
      <div className="table-toolbar">
        <div><h2>Daftar responden</h2><p>{pagination.total} responden ditemukan</p></div>
        <div className="filter-row">
          <label className="search-box"><Search size={17} /><input placeholder="Cari nama atau email" value={search} onChange={(e) => { setSearch(e.target.value); filter(e.target.value, status); }} /></label>
          <select value={status} onChange={(e) => { setStatus(e.target.value); filter(search, e.target.value); }}><option value="">Semua status</option><option value="active">Aktif</option><option value="inactive">Nonaktif</option></select>
        </div>
      </div>
      {error && <p className="table-error">{error}</p>}
      <div className="table-wrap"><table><thead><tr><th>Responden</th><th>Baseline</th><th>Tekanan awal</th><th>Status</th><th>Aksi</th></tr></thead><tbody>{items.map((item) => <tr key={item.uid}><td><strong>{item.fullName}</strong><span>{item.email}</span></td><td>{item.baselineCompleted ? 'Lengkap' : 'Belum lengkap'}</td><td>{item.baselineSystolic ?? '-'} / {item.baselineDiastolic ?? '-'}</td><td><Status active={item.isActive} /></td><td><div className="row-actions"><button className="icon-button" onClick={() => toggle(item)} aria-label="Ubah status" title={item.isActive ? 'Nonaktifkan akun' : 'Aktifkan akun'}>{item.isActive ? <UserX size={16} /> : <UserCheck size={16} />}</button><button className="icon-button" onClick={() => open(item.uid)} aria-label="Lihat detail" title="Lihat detail"><ChevronRight size={18} /></button></div></td></tr>)}</tbody></table></div>
      {!items.length && <EmptyState text="Tidak ada responden yang cocok." />}
      <PaginationControls
        total={pagination.total}
        page={pagination.page}
        pageSize={pagination.limit}
        itemLabel="responden"
        onPageChange={(nextPage) => filter(search, status, nextPage, pagination.limit)}
        onPageSizeChange={(nextPageSize) => filter(search, status, 1, nextPageSize)}
      />
    </section>
    {loading && <div className="modal-backdrop"><div className="modal loading-modal"><LoaderCircle className="spin" /> Memproses responden...</div></div>}
    {detail && <RespondentModal detail={detail} onClose={() => setDetail(null)} />}
  </>;
}

function RespondentModal({ detail, onClose }: { detail: RespondentDetail; onClose: () => void }) {
  const pressureChart = [...detail.bloodPressures].reverse().slice(-10).map((item) => ({ date: item.measuredDate.slice(5), systolic: item.systolic, diastolic: item.diastolic }));
  const weightChart = [...detail.weightLogs].reverse().slice(-10).map((item) => ({ date: item.measuredDate.slice(5), weight: item.weightKg }));
  const nutritionByDate = detail.foodLogs.reduce<Record<string, { date: string; sodium: number; calories: number; sugar: number }>>((result, log) => {
    const current = result[log.logDate] ?? { date: log.logDate.slice(5), sodium: 0, calories: 0, sugar: 0 };
    current.sodium += Number(log.totals?.sodiumMg ?? 0);
    current.calories += Number(log.totals?.caloriesKcal ?? 0);
    current.sugar += Number(log.totals?.sugarGram ?? 0);
    result[log.logDate] = current;
    return result;
  }, {});
  const nutritionChart = Object.entries(nutritionByDate).sort(([left], [right]) => left.localeCompare(right)).slice(-14).map(([, value]) => value);
  const score = detail.complianceScores[0];
  return <div className="modal-backdrop"><article className="modal detail-modal">
    <header className="detail-modal-header">
      <div><p className="eyebrow">Detail Responden</p><h2>{detail.respondent.fullName}</h2><p className="muted">{detail.respondent.email}</p></div>
      <button className="modal-close" onClick={onClose} aria-label="Tutup detail"><X size={20} /></button>
    </header>
    <div className="detail-modal-body">
      <div className="detail-metrics"><div><span>Umur</span><strong>{detail.respondent.age ?? '-'}</strong></div><div><span>Berat awal</span><strong>{detail.respondent.baselineWeightKg ?? '-'} kg</strong></div><div><span>Catatan makan</span><strong>{detail.foodLogs.length}</strong></div><div><span>Skor terakhir</span><strong>{score?.scorePercent ?? '-'}%</strong><small>{score?.status?.replaceAll('_', ' ')}</small></div></div>
      <section className="detail-section"><div className="detail-section-heading"><h3>Kondisi tubuh</h3><span>Riwayat pengukuran terbaru</span></div><div className="health-chart-grid">
        <ChartPanel title="Tekanan darah" note="Sistolik dan diastolik" empty={!pressureChart.length}><Chart data={pressureChart} lines={[['systolic','#e85d50'],['diastolic','#167d68']]} height={210} /></ChartPanel>
        <ChartPanel title="Berat badan" note="Perubahan berat dalam kg" empty={!weightChart.length}><Chart data={weightChart} lines={[['weight','#3178c6']]} height={210} /></ChartPanel>
      </div></section>
      <section className="detail-section"><div className="detail-section-heading"><h3>Tren asupan harian</h3><span>Akumulasi seluruh waktu makan per tanggal</span></div><div className="nutrition-chart-grid">
        <ChartPanel title="Natrium" note="Target harian maksimal 2.000 mg" empty={!nutritionChart.length}><Chart data={nutritionChart} lines={[['sodium','#08745f']]} height={190} unit="mg" /></ChartPanel>
        <ChartPanel title="Kalori" note="Total energi tercatat" empty={!nutritionChart.length}><Chart data={nutritionChart} lines={[['calories','#e85d50']]} height={190} unit="kkal" /></ChartPanel>
        <ChartPanel title="Gula" note="Total gula tercatat" empty={!nutritionChart.length}><Chart data={nutritionChart} lines={[['sugar','#b65371']]} height={190} unit="g" /></ChartPanel>
      </div></section>
      <section className="detail-section"><div className="detail-section-heading"><h3>Catatan makanan terbaru</h3><span>{detail.foodLogs.length} catatan tersimpan</span></div><div className="compact-history">{detail.foodLogs.slice(0, 8).map((log) => <div key={log.id}><strong>{log.mealCategory.replaceAll('_', ' ')}</strong><span>{log.logDate}</span><small>{log.totals?.sodiumMg ?? 0} mg natrium · {log.totals?.caloriesKcal ?? 0} kkal · {log.totals?.sugarGram ?? 0} g gula</small></div>)}{!detail.foodLogs.length && <EmptyState text="Belum ada catatan makanan." />}</div></section>
    </div>
  </article></div>;
}

function ChartPanel({ title, note, empty, children }: { title: string; note: string; empty: boolean; children: React.ReactNode }) {
  return <article className="chart-panel"><div><strong>{title}</strong><span>{note}</span></div>{empty ? <EmptyState text="Belum ada data." /> : children}</article>;
}

function Chart({ data, lines, height = 230, unit = '' }: { data: Array<Record<string, string | number>>; lines: Array<[string, string]>; height?: number; unit?: string }) {
  return <div className="chart"><ResponsiveContainer width="100%" height={height}><LineChart data={data} margin={{ top: 12, right: 12, left: -18, bottom: 0 }}><CartesianGrid stroke="#e5e7eb" strokeDasharray="4 4" /><XAxis dataKey="date" fontSize={10} tickLine={false} /><YAxis fontSize={10} tickLine={false} /><Tooltip formatter={(value) => `${value} ${unit}`} />{lines.map(([key,color]) => <Line key={key} type="monotone" dataKey={key} stroke={color} strokeWidth={2.5} dot={{ r: 2 }} activeDot={{ r: 4 }} />)}</LineChart></ResponsiveContainer></div>;
}

function StatisticsView({ statistics, range, setRange, onCalculate }: { statistics: Statistics | null; range: DateRange; setRange: (range: DateRange) => void; onCalculate: () => void }) {
  const values = [['Kepatuhan rata-rata', `${statistics?.averageCompliance ?? 0}%`],['Tekanan darah rata-rata', `${statistics?.averageSystolic ?? '-'} / ${statistics?.averageDiastolic ?? '-'}`],['Natrium rata-rata', `${statistics?.averageSodiumMg ?? 0} mg`],['Gula rata-rata', `${statistics?.averageSugarGram ?? 0} g`]];
  const counts = [{ name: 'Makanan', value: statistics?.foodLogCount ?? 0 },{ name: 'Tekanan', value: statistics?.bloodPressureCount ?? 0 },{ name: 'Berat', value: statistics?.weightLogCount ?? 0 }];
  return <><DateFilter range={range} setRange={setRange} action={onCalculate} /><div className="stats-layout"><section className="panel"><PanelHeader title="Statistik penelitian" note="Mengikuti periode yang dipilih" /><div className="stat-blocks">{values.map(([label,value]) => <div key={label}><span>{label}</span><strong>{value}</strong></div>)}</div></section><section className="panel"><PanelHeader title="Volume pencatatan" note="Jumlah input berdasarkan kategori" /><div className="bar-list">{counts.map((item) => <div key={item.name}><span>{item.name}</span><div className="progress"><i style={{ width: `${Math.min(item.value * 5,100)}%` }} /></div><strong>{item.value}</strong></div>)}</div></section></div></>;
}

function ActivitiesView({ token, activities, initialPagination, range, setRange }: { token: string; activities: ActivityItem[]; initialPagination: Pagination; range: DateRange; setRange: (range: DateRange) => void }) {
  const [items, setItems] = useState(activities);
  const [pagination, setPagination] = useState(initialPagination);
  const [loading, setLoading] = useState(false);

  async function loadActivities(nextRange = range, nextPage = 1, nextLimit = pagination.limit) {
    setLoading(true);
    try {
      const result = await getActivities(token, nextRange, nextPage, nextLimit);
      setItems(result.items);
      setPagination(result.pagination);
    } finally {
      setLoading(false);
    }
  }

  function updateRange(nextRange: DateRange) {
    setRange(nextRange);
    loadActivities(nextRange, 1, pagination.limit);
  }

  return <><DateFilter range={range} setRange={updateRange} /><section className="panel"><PanelHeader title="Log aktivitas responden" note={loading ? 'Memuat aktivitas...' : 'Makanan, tekanan darah, dan berat badan'} /><ActivityList items={items} /><PaginationControls total={pagination.total} page={pagination.page} pageSize={pagination.limit} itemLabel="aktivitas" onPageChange={(nextPage) => loadActivities(range, nextPage, pagination.limit)} onPageSizeChange={(nextPageSize) => loadActivities(range, 1, nextPageSize)} /></section></>;
}

function DateFilter({ range, setRange, action }: { range: DateRange; setRange: (range: DateRange) => void; action?: () => void }) {
  return <section className="date-filter"><div><CalendarDays size={18} /><span>Periode data</span></div><label>Mulai<input type="date" value={range.startDate ?? ''} onChange={(e) => setRange({ ...range, startDate: e.target.value || undefined })} /></label><label>Selesai<input type="date" value={range.endDate ?? ''} onChange={(e) => setRange({ ...range, endDate: e.target.value || undefined })} /></label>{action && <button className="primary-button" onClick={action}><RefreshCw size={16} /> Hitung ulang kepatuhan</button>}</section>;
}

function ActivityList({ items }: { items: ActivityItem[] }) {
  return <div className="activity-list">{items.map((item,index) => <div key={`${item.userId}-${item.date}-${index}`}><div className={`activity-icon ${item.type}`}><Activity size={16} /></div><div><strong>{item.fullName}</strong><span>{item.detail.replaceAll('_',' ')}</span></div><time>{item.date}</time></div>)}{!items.length && <EmptyState text="Belum ada aktivitas pada periode ini." />}</div>;
}
function PanelHeader({ title, note, action }: { title: string; note: string; action?: () => void }) { return <div className="panel-header"><div><h2>{title}</h2><p>{note}</p></div>{action && <button className="text-button" onClick={action}>Lihat semua <ChevronRight size={15} /></button>}</div>; }
function Status({ active }: { active: boolean }) { return <span className={`status ${active ? 'active' : 'inactive'}`}>{active ? 'Aktif' : 'Nonaktif'}</span>; }
function EmptyState({ text }: { text: string }) { return <p className="empty-state">{text}</p>; }
function FullLoader({ label, compact = false }: { label: string; compact?: boolean }) { return <div className={`full-loader ${compact ? 'compact' : ''}`}><LoaderCircle className="spin" size={26} /><span>{label}</span></div>; }
function pageTitle(view: View) { return ({ overview: 'Ringkasan Penelitian', respondents: 'Daftar Responden', statistics: 'Statistik Penelitian', activities: 'Aktivitas Responden', content: 'Kelola Konten Kesehatan' })[view]; }
