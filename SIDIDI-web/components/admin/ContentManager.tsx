'use client';

import {
  BookOpen,
  ClipboardList,
  ImageUp,
  LoaderCircle,
  Pencil,
  Plus,
  Soup,
  Trash2,
  X,
} from 'lucide-react';
import { useMemo, useState } from 'react';
import {
  deleteContent,
  saveContent,
  uploadImage,
  type ContentData,
  type ContentKind,
  type ContentRecord,
} from '@/services/adminApi';

const groups: Array<{ kind: ContentKind; label: string; icon: typeof Soup }> = [
  { kind: 'foods', label: 'Master Makanan', icon: Soup },
  { kind: 'recipes', label: 'Resep', icon: BookOpen },
  { kind: 'recommendations', label: 'Rekomendasi', icon: ClipboardList },
  { kind: 'educations', label: 'Edukasi', icon: BookOpen },
];

const empty: Record<ContentKind, Record<string, unknown>> = {
  foods: {
    name: '', category: 'makanan_pokok', servingLabel: '', servingSize: 1,
    servingUnit: 'porsi', caloriesKcal: 0, sodiumMg: 0, sugarGram: 0, isActive: true,
  },
  recipes: {
    title: '', description: '', imageUrl: '', tags: '', mealCategories: '',
    ingredients: '', instructions: '', caloriesKcal: 0, sodiumMg: 0, sugarGram: 0,
  },
  recommendations: {
    title: '', description: '', mealCategory: 'sarapan', items: '', isActive: true,
    validFrom: '', validTo: '',
  },
  educations: {
    title: '', excerpt: '', content: '', category: 'Hipertensi', imageUrl: '',
    isPublished: true,
  },
};

const arrayFields = new Set(['tags', 'mealCategories', 'ingredients', 'instructions']);
const numberFields = new Set(['servingSize', 'caloriesKcal', 'sodiumMg', 'sugarGram']);

function text(value: unknown) {
  return typeof value === 'string' ? value : '';
}

function editValues(item: ContentRecord) {
  const values = { ...(item as unknown as Record<string, unknown>) };
  arrayFields.forEach((field) => {
    if (Array.isArray(values[field])) values[field] = (values[field] as string[]).join('\n');
  });
  if (Array.isArray(values.items)) {
    values.items = (values.items as Array<Record<string, unknown>>)
      .map((entry) => text(entry.label ?? entry.name ?? entry.title) || JSON.stringify(entry))
      .join('\n');
  }
  return values;
}

function payload(values: Record<string, unknown>, kind: ContentKind) {
  const result = { ...values };
  arrayFields.forEach((field) => {
    if (field in result) {
      result[field] = text(result[field]).split('\n').map((item) => item.trim()).filter(Boolean);
    }
  });
  numberFields.forEach((field) => {
    if (field in result) result[field] = Number(result[field] || 0);
  });
  if (kind === 'recommendations') {
    result.items = text(result.items).split('\n').map((item) => item.trim()).filter(Boolean)
      .map((label) => ({ label }));
    if (!result.validFrom) result.validFrom = null;
    if (!result.validTo) result.validTo = null;
  }
  delete result.id;
  return result;
}

export function ContentManager({
  token,
  initial,
  onReload,
}: {
  token: string;
  initial: ContentData;
  onReload: () => Promise<void>;
}) {
  const [kind, setKind] = useState<ContentKind>('foods');
  const [editing, setEditing] = useState<ContentRecord | 'new' | null>(null);
  const [busy, setBusy] = useState(false);
  const [message, setMessage] = useState('');
  const current = initial[kind] as ContentRecord[];

  async function remove(item: ContentRecord) {
    const label = 'name' in item ? item.name : item.title;
    if (!window.confirm(`Nonaktifkan "${label}"?`)) return;
    setBusy(true);
    try {
      await deleteContent(token, kind, item.id);
      await onReload();
      setMessage('Konten berhasil dinonaktifkan.');
    } catch (reason) {
      setMessage(reason instanceof Error ? reason.message : 'Gagal menonaktifkan konten.');
    } finally {
      setBusy(false);
    }
  }

  return (
    <>
      <section className="panel content-manager">
        <div className="manager-head">
          <div>
            <h2>Pengelolaan Konten</h2>
            <p>Konten aktif yang tampil pada aplikasi responden.</p>
          </div>
          <button className="primary-button" onClick={() => setEditing('new')}>
            <Plus size={17} /> Tambah {groups.find((item) => item.kind === kind)?.label}
          </button>
        </div>
        <div className="content-tabs">
          {groups.map((group) => (
            <button
              key={group.kind}
              className={kind === group.kind ? 'active' : ''}
              onClick={() => setKind(group.kind)}
            >
              <group.icon size={17} /><span>{group.label}</span><strong>{initial[group.kind].length}</strong>
            </button>
          ))}
        </div>
        {message && <div className="inline-message">{message}</div>}
        <div className="managed-list">
          {current.map((item) => <ContentRow key={item.id} item={item} kind={kind} onEdit={() => setEditing(item)} onRemove={() => remove(item)} />)}
          {!current.length && <p className="empty-state">Belum ada konten aktif pada kategori ini.</p>}
        </div>
      </section>
      {editing && (
        <ContentEditor
          token={token}
          kind={kind}
          item={editing === 'new' ? undefined : editing}
          onClose={() => setEditing(null)}
          onSaved={async () => {
            setEditing(null);
            await onReload();
            setMessage('Konten berhasil disimpan.');
          }}
        />
      )}
      {busy && <div className="modal-backdrop"><div className="modal loading-modal"><LoaderCircle className="spin" /> Memproses konten...</div></div>}
    </>
  );
}

function ContentRow({
  item,
  kind,
  onEdit,
  onRemove,
}: {
  item: ContentRecord;
  kind: ContentKind;
  onEdit: () => void;
  onRemove: () => void;
}) {
  const data = item as unknown as Record<string, unknown>;
  const title = text(data.name ?? data.title);
  const image = text(data.imageUrl);
  const meta = useMemo(() => {
    if (kind === 'foods') return `${text(data.category).replaceAll('_', ' ')} · ${data.sodiumMg ?? 0} mg natrium`;
    if (kind === 'recipes') return `${data.caloriesKcal ?? 0} kkal · ${data.sodiumMg ?? 0} mg natrium`;
    if (kind === 'educations') return text(data.category);
    return text(data.mealCategory).replaceAll('_', ' ') || 'Semua waktu makan';
  }, [data, kind]);
  return (
    <article className="managed-row">
      {image ? <div className="content-thumb" style={{ backgroundImage: `url("${image}")` }} /> : <div className="content-thumb placeholder"><Soup size={19} /></div>}
      <div><strong>{title}</strong><span>{meta}</span></div>
      <div className="row-actions">
        <button className="icon-button" onClick={onEdit} aria-label={`Edit ${title}`}><Pencil size={16} /></button>
        <button className="icon-button danger" onClick={onRemove} aria-label={`Nonaktifkan ${title}`}><Trash2 size={16} /></button>
      </div>
    </article>
  );
}

function ContentEditor({
  token,
  kind,
  item,
  onClose,
  onSaved,
}: {
  token: string;
  kind: ContentKind;
  item?: ContentRecord;
  onClose: () => void;
  onSaved: () => Promise<void>;
}) {
  const [values, setValues] = useState<Record<string, unknown>>(() => item ? editValues(item) : { ...empty[kind] });
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState('');
  const [uploading, setUploading] = useState(false);

  function set(field: string, value: unknown) {
    setValues((current) => ({ ...current, [field]: value }));
  }

  async function upload(file?: File) {
    if (!file || (kind !== 'recipes' && kind !== 'educations')) return;
    setUploading(true);
    setError('');
    try {
      set('imageUrl', await uploadImage(token, file, kind));
    } catch (reason) {
      setError(reason instanceof Error ? reason.message : 'Gagal mengunggah gambar.');
    } finally {
      setUploading(false);
    }
  }

  async function submit(event: React.FormEvent) {
    event.preventDefault();
    setBusy(true);
    setError('');
    try {
      await saveContent(token, kind, payload(values, kind), item?.id);
      await onSaved();
    } catch (reason) {
      setError(reason instanceof Error ? reason.message : 'Gagal menyimpan konten.');
    } finally {
      setBusy(false);
    }
  }

  return (
    <div className="modal-backdrop">
      <form className="modal editor-modal" onSubmit={submit}>
        <button type="button" className="modal-close" onClick={onClose}><X size={20} /></button>
        <p className="eyebrow">{item ? 'Edit Konten' : 'Konten Baru'}</p>
        <h2>{groups.find((group) => group.kind === kind)?.label}</h2>
        <div className="form-grid">
          {kind === 'foods' && <FoodFields values={values} set={set} />}
          {kind === 'recipes' && <RecipeFields values={values} set={set} />}
          {kind === 'recommendations' && <RecommendationFields values={values} set={set} />}
          {kind === 'educations' && <EducationFields values={values} set={set} />}
        </div>
        {['recipes', 'educations'].includes(kind) && (
          <label className="upload-control">
            <ImageUp size={18} /> {uploading ? 'Mengunggah gambar...' : 'Pilih dan unggah gambar'}
            <input type="file" accept="image/jpeg,image/png,image/webp" disabled={uploading} onChange={(event) => upload(event.target.files?.[0])} />
          </label>
        )}
        {text(values.imageUrl) && <div className="upload-preview" style={{ backgroundImage: `url("${text(values.imageUrl)}")` }} />}
        {error && <p className="form-error">{error}</p>}
        <div className="modal-actions">
          <button type="button" className="secondary-button" onClick={onClose}>Batal</button>
          <button className="primary-button" disabled={busy || uploading}>{busy ? <LoaderCircle className="spin" size={17} /> : null} Simpan</button>
        </div>
      </form>
    </div>
  );
}

type Setter = (field: string, value: unknown) => void;
type FieldsProps = { values: Record<string, unknown>; set: Setter };
const Input = ({ label, field, values, set, type = 'text' }: FieldsProps & { label: string; field: string; type?: string }) => (
  <label>{label}<input type={type} value={String(values[field] ?? '')} onChange={(event) => set(field, event.target.value)} required /></label>
);
const Area = ({ label, field, values, set, rows = 4 }: FieldsProps & { label: string; field: string; rows?: number }) => (
  <label className="full-field">{label}<textarea rows={rows} value={text(values[field])} onChange={(event) => set(field, event.target.value)} required /></label>
);
const Toggle = ({ label, field, values, set }: FieldsProps & { label: string; field: string }) => (
  <label className="toggle-field"><input type="checkbox" checked={values[field] !== false} onChange={(event) => set(field, event.target.checked)} />{label}</label>
);

function FoodFields(props: FieldsProps) {
  return <><Input {...props} label="Nama makanan" field="name" /><label>Kategori<select value={text(props.values.category)} onChange={(e) => props.set('category', e.target.value)}>{['makanan_pokok','lauk','sayur','buah','minuman','camilan'].map((x) => <option key={x} value={x}>{x.replaceAll('_',' ')}</option>)}</select></label><Input {...props} label="Label porsi" field="servingLabel" /><Input {...props} label="Ukuran porsi" field="servingSize" type="number" /><Input {...props} label="Satuan porsi" field="servingUnit" /><Input {...props} label="Kalori (kkal)" field="caloriesKcal" type="number" /><Input {...props} label="Natrium (mg)" field="sodiumMg" type="number" /><Input {...props} label="Gula (gram)" field="sugarGram" type="number" /><Toggle {...props} label="Aktif di aplikasi" field="isActive" /></>;
}
function RecipeFields(props: FieldsProps) {
  return <><Input {...props} label="Judul resep" field="title" /><Input {...props} label="URL gambar" field="imageUrl" /><Area {...props} label="Deskripsi" field="description" rows={3} /><Area {...props} label="Bahan (satu per baris)" field="ingredients" /><Area {...props} label="Langkah memasak (satu per baris)" field="instructions" /><Area {...props} label="Tag (satu per baris)" field="tags" rows={2} /><Area {...props} label="Kategori makan (satu per baris)" field="mealCategories" rows={2} /><Input {...props} label="Kalori (kkal)" field="caloriesKcal" type="number" /><Input {...props} label="Natrium (mg)" field="sodiumMg" type="number" /><Input {...props} label="Gula (gram)" field="sugarGram" type="number" /></>;
}
function RecommendationFields(props: FieldsProps) {
  return <><Input {...props} label="Judul rekomendasi" field="title" /><label>Kategori makan<select value={text(props.values.mealCategory)} onChange={(e) => props.set('mealCategory', e.target.value)}>{['sarapan','makan_siang','makan_malam','camilan'].map((x) => <option key={x} value={x}>{x.replaceAll('_',' ')}</option>)}</select></label><Area {...props} label="Deskripsi" field="description" /><Area {...props} label="Item rekomendasi (satu per baris)" field="items" /><Input {...props} label="Mulai berlaku" field="validFrom" type="date" /><Input {...props} label="Selesai berlaku" field="validTo" type="date" /><Toggle {...props} label="Rekomendasi aktif" field="isActive" /></>;
}
function EducationFields(props: FieldsProps) {
  return <><Input {...props} label="Judul artikel" field="title" /><Input {...props} label="Kategori" field="category" /><Input {...props} label="URL gambar" field="imageUrl" /><Area {...props} label="Ringkasan" field="excerpt" /><Area {...props} label="Isi artikel" field="content" rows={8} /><Toggle {...props} label="Terbitkan artikel" field="isPublished" /></>;
}
