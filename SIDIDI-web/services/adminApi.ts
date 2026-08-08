export const API_BASE_URL =
  process.env.NEXT_PUBLIC_SIDIDI_API_BASE_URL ??
  'https://asia-southeast2-sididi-menupintar.cloudfunctions.net/sididiApi/api/v1';

export type UserProfile = {
  uid: string;
  role: 'admin' | 'responden';
  fullName: string;
  email: string;
  isActive: boolean;
};

export type AdminSummary = {
  totalRespondents: number;
  activeRespondents: number;
  totalFoodLogs: number;
  totalBloodPressureLogs: number;
  averageSystolic: number | null;
  averageDiastolic: number | null;
};

export type Respondent = UserProfile & {
  baselineCompleted: boolean;
  age?: number;
  heightCm?: number;
  baselineWeightKg?: number;
  baselineSystolic?: number;
  baselineDiastolic?: number;
};

export type Statistics = {
  totalRespondents: number;
  activeRespondents: number;
  needsFollowUp: number;
  averageCompliance: number | null;
  averageSystolic: number | null;
  averageDiastolic: number | null;
  averageSodiumMg: number | null;
  averageSugarGram: number | null;
  foodLogCount: number;
  bloodPressureCount: number;
  weightLogCount: number;
};

export type Activity = {
  type: 'food_log' | 'blood_pressure' | 'weight';
  userId: string;
  fullName: string;
  date: string;
  detail: string;
};

export type BloodPressure = {
  id: string;
  systolic: number;
  diastolic: number;
  measuredDate: string;
};

export type WeightLog = {
  id: string;
  weightKg: number;
  measuredDate: string;
};

export type FoodLog = {
  id: string;
  logDate: string;
  mealCategory: string;
  totals?: { caloriesKcal?: number; sodiumMg?: number; sugarGram?: number };
};

export type ComplianceScore = {
  scorePercent: number;
  status: string;
  periodStart?: string;
  periodEnd: string;
  foodLogDays?: number;
};

export type RespondentDetail = {
  respondent: Respondent;
  bloodPressures: BloodPressure[];
  weightLogs: WeightLog[];
  foodLogs: FoodLog[];
  complianceScores: ComplianceScore[];
};

export type Food = {
  id: string;
  name: string;
  category: string;
  servingLabel: string;
  servingSize: number;
  servingUnit: string;
  caloriesKcal: number;
  sodiumMg: number;
  sugarGram: number;
  isActive?: boolean;
};

export type Recipe = {
  id: string;
  title: string;
  description: string;
  imageUrl: string;
  tags: string[];
  mealCategories: string[];
  ingredients: string[];
  instructions: string[];
  caloriesKcal: number;
  sodiumMg: number;
  sugarGram: number;
  cycleDay?: number;
  cycleMeal?: string;
  servingTime?: string;
  sourceName?: string;
  sourceReferences?: string[];
  isActive?: boolean;
};

export type Recommendation = {
  id: string;
  title: string;
  description: string;
  mealCategory?: string | null;
  items: Array<Record<string, unknown>>;
  isActive?: boolean;
  validFrom?: string | null;
  validTo?: string | null;
};

export type Education = {
  id: string;
  title: string;
  excerpt: string;
  content: string;
  category: string;
  imageUrl?: string | null;
  isPublished?: boolean;
};

export type ContentData = {
  foods: Food[];
  recipes: Recipe[];
  recommendations: Recommendation[];
  educations: Education[];
};

export type ContentKind = keyof ContentData;
export type ContentRecord = ContentData[ContentKind][number];
export type DateRange = { startDate?: string; endDate?: string };
export type Pagination = {
  page: number;
  limit: number;
  total: number;
  totalPages: number;
  hasNextPage?: boolean;
  hasPreviousPage?: boolean;
};
export type Paginated<T> = {
  items: T[];
  pagination: Pagination;
};
export type ContentPageData = {
  data: ContentData;
  pagination: Record<ContentKind, Pagination>;
};

async function request<T>(
  path: string,
  options: RequestInit = {},
  token?: string,
): Promise<T> {
  const response = await fetch(`${API_BASE_URL}${path}`, {
    ...options,
    headers: {
      'Content-Type': 'application/json',
      ...(token ? { Authorization: `Bearer ${token}` } : {}),
      ...options.headers,
    },
    cache: 'no-store',
  });
  const payload = (await response.json()) as { data?: T; message?: string };
  if (!response.ok || !payload.data) {
    throw new Error(payload.message ?? 'Gagal mengambil data SIDIDI');
  }
  return payload.data;
}

function query(values: Record<string, string | undefined>) {
  const params = new URLSearchParams();
  Object.entries(values).forEach(([key, value]) => {
    if (value) params.set(key, value);
  });
  const result = params.toString();
  return result ? `?${result}` : '';
}

function pagination(data: { pagination?: Pagination }, fallbackTotal: number, limit: number): Pagination {
  return data.pagination ?? {
    page: 1,
    limit,
    total: fallbackTotal,
    totalPages: Math.max(1, Math.ceil(fallbackTotal / limit)),
  };
}

export async function loginBackend(token: string) {
  const data = await request<{ user: UserProfile }>('/auth/login', { method: 'POST' }, token);
  return data.user;
}

export async function getAdminSummary(token: string) {
  const data = await request<{ summary: AdminSummary }>('/admin/dashboard-summary', {}, token);
  return data.summary;
}

export async function getRespondents(token: string, search = '', status = '', page = 1, limit = 10): Promise<Paginated<Respondent>> {
  const data = await request<{ respondents: Respondent[]; pagination?: Pagination }>(
    `/admin/respondents${query({ page: String(page), limit: String(limit), search, status })}`,
    {},
    token,
  );
  return {
    items: data.respondents,
    pagination: pagination(data, data.respondents.length, limit),
  };
}

export async function getRespondentDetail(token: string, uid: string) {
  return request<RespondentDetail>(`/admin/respondents/${uid}`, {}, token);
}

export async function updateUserAccess(
  token: string,
  uid: string,
  values: Partial<Pick<UserProfile, 'role' | 'isActive'>>,
) {
  const data = await request<{ user: UserProfile }>(
    `/admin/users/${uid}/access`,
    { method: 'PATCH', body: JSON.stringify(values) },
    token,
  );
  return data.user;
}

export async function getStatistics(token: string, range: DateRange = {}) {
  const data = await request<{ statistics: Statistics }>(
    `/admin/statistics${query(range)}`,
    {},
    token,
  );
  return data.statistics;
}

export async function recalculateCompliance(token: string, range: DateRange = {}) {
  return request<{ scores: ComplianceScore[] }>(
    `/admin/compliance/recalculate${query(range)}`,
    { method: 'POST' },
    token,
  );
}

export async function getActivities(token: string, range: DateRange = {}, page = 1, limit = 10): Promise<Paginated<Activity>> {
  const data = await request<{ activities: Activity[]; pagination?: Pagination }>(
    `/admin/activities${query({ ...range, page: String(page), limit: String(limit) })}`,
    {},
    token,
  );
  return {
    items: data.activities,
    pagination: pagination(data, data.activities.length, limit),
  };
}

const contentPaths: Record<ContentKind, string> = {
  foods: '/foods',
  recipes: '/recipes',
  recommendations: '/recommendations',
  educations: '/educations',
};

export async function getContent(limit = 10): Promise<ContentPageData> {
  const [foods, recommendations, educations, recipes] = await Promise.all([
    getContentPage('foods', { page: 1, limit }),
    getContentPage('recommendations', { page: 1, limit }),
    getContentPage('educations', { page: 1, limit }),
    getContentPage('recipes', { page: 1, limit }),
  ]);
  return {
    data: {
      foods: foods.items as Food[],
      recommendations: recommendations.items as Recommendation[],
      educations: educations.items as Education[],
      recipes: recipes.items as Recipe[],
    },
    pagination: {
      foods: foods.pagination,
      recommendations: recommendations.pagination,
      educations: educations.pagination,
      recipes: recipes.pagination,
    },
  };
}

export async function getContentPage(
  kind: ContentKind,
  {
    page = 1,
    limit = 10,
    search = '',
    filter = '',
  }: { page?: number; limit?: number; search?: string; filter?: string } = {},
): Promise<Paginated<ContentRecord>> {
  const data = await request<Record<ContentKind, ContentRecord[]> & { pagination?: Pagination }>(
    `${contentPaths[kind]}${query({ page: String(page), limit: String(limit), search, filter })}`,
  );
  const items = data[kind] ?? [];
  return {
    items,
    pagination: pagination(data, items.length, limit),
  };
}

export async function saveContent(
  token: string,
  kind: ContentKind,
  values: Record<string, unknown>,
  id?: string,
) {
  return request<Record<string, ContentRecord>>(
    `${contentPaths[kind]}${id ? `/${id}` : ''}`,
    { method: id ? 'PUT' : 'POST', body: JSON.stringify(values) },
    token,
  );
}

export async function deleteContent(token: string, kind: ContentKind, id: string) {
  return request<Record<string, ContentRecord>>(
    `${contentPaths[kind]}/${id}`,
    { method: 'DELETE' },
    token,
  );
}

export async function uploadImage(
  token: string,
  file: File,
  folder: 'recipes' | 'educations' | 'profiles',
) {
  const data = await request<{
    upload: {
      uploadUrl: string;
      publicUrl: string;
      requiredHeaders: Record<string, string>;
    };
  }>(
    '/admin/uploads/signed-url',
    {
      method: 'POST',
      body: JSON.stringify({ fileName: file.name, contentType: file.type, folder }),
    },
    token,
  );
  const uploaded = await fetch(data.upload.uploadUrl, {
    method: 'PUT',
    headers: data.upload.requiredHeaders,
    body: file,
  });
  if (!uploaded.ok) throw new Error('Gagal mengunggah gambar ke Firebase Storage');
  return data.upload.publicUrl;
}

export async function downloadExport(token: string, range: DateRange = {}) {
  const response = await fetch(`${API_BASE_URL}/admin/export${query(range)}`, {
    headers: { Authorization: `Bearer ${token}` },
  });
  if (!response.ok) throw new Error('Gagal mengunduh export penelitian');
  const blob = await response.blob();
  const url = URL.createObjectURL(blob);
  const anchor = document.createElement('a');
  anchor.href = url;
  anchor.download = `sididi-export-${range.startDate || 'terbaru'}-${range.endDate || 'terbaru'}.csv`;
  anchor.click();
  URL.revokeObjectURL(url);
}
