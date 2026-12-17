<script setup>
import { computed, onMounted, reactive, ref } from 'vue'
import FilterPanel from '../shared/FilterPanel.vue'
import DataTableCard from '../shared/DataTableCard.vue'
import { isAdmin } from '../../utils/auth.js'

const props = defineProps({
  title: { type: String, default: '' }, // do router truyền vào (Header dùng), không hiển thị ở đây
  // Dữ liệu từ API (nối database sau). Mỗi phần tử:
  // id, companyName, shortName, industry, area, contactName, contactPhone,
  // taxCode, status ('active'|'inactive')
  items: { type: Array, default: () => [] },
  loading: { type: Boolean, default: false },
})

const fetchedItems = ref([])
const isFetching = ref(false)

function mapFactory(item) {
  return {
    id: item.maNhaMay,
    companyName: item.tenNhaMay || '',
    shortName: item.maNhaMay || '',
    industry: item.nganhNgheSanXuat || '—',
    area: [item.khuCongNghiep, item.tinhThanhPho].filter(Boolean).join(', ') || '—',
    contactName: item.diaChiChiTiet || '—',
    contactPhone: '—',
    taxCode: '—',
    status: item.trangThaiHopTac ? 'active' : 'inactive',
  }
}

onMounted(async () => {
  if (props.items.length > 0) return
  isFetching.value = true
  try {
    const res = await fetch('/api/nha-may')
    if (!res.ok) throw new Error(`HTTP ${res.status}`)
    const data = await res.json()
    fetchedItems.value = Array.isArray(data) ? data.map(mapFactory) : []
  } catch {
    fetchedItems.value = []
  } finally {
    isFetching.value = false
  }
})

const allItems = computed(() => (props.items.length > 0 ? props.items : fetchedItems.value))
const isLoading = computed(() => props.loading || isFetching.value)

const STATUS = {
  active: { label: 'Hoạt động', tone: 'success' },
  inactive: { label: 'Ngừng', tone: 'secondary' },
}

const empty = () => ({ search: '', area: '', status: '' })
const draft = reactive(empty())
const applied = ref(empty())

const norm = (s) => String(s ?? '').toLowerCase()
const filtered = computed(() => {
  const f = applied.value
  const q = norm(f.search)
  return allItems.value.filter((c) => {
    if (q && ![c.companyName, c.shortName, c.area, c.industry].some((v) => norm(v).includes(q))) return false
    if (f.area && !norm(c.area).includes(norm(f.area))) return false
    if (f.status && c.status !== f.status) return false
    return true
  })
})
const activeCount = computed(() => Object.values(applied.value).filter(Boolean).length)

function apply() { applied.value = { ...draft } }
function clear() { Object.assign(draft, empty()); apply() }

const columns = [
  { key: 'companyName', label: 'Nhà máy', sortable: true, nowrap: true },
  { key: 'industry', label: 'Ngành', nowrap: true },
  { key: 'area', label: 'Khu vực', nowrap: true },
  { key: 'contactName', label: 'Liên hệ', nowrap: true },
  { key: 'contactPhone', label: 'Điện thoại', nowrap: true },
  { key: 'taxCode', label: 'MST', nowrap: true },
  { key: 'status', label: 'Trạng thái' },
]
</script>

<template>
  <div class="gt-page">
    <div class="gt-page-head">
      <div>
        <h1 class="gt-page-title">Quản lý nhà máy</h1>
        <p class="gt-page-sub">{{ filtered.length }} nhà máy · Doanh nghiệp / khách hàng tuyển dụng</p>
      </div>
      <div class="d-flex flex-wrap gap-2">
        <button v-if="isAdmin()" type="button" class="btn btn-success btn-sm"><i class="bi bi-plus-lg me-1" />Thêm nhà máy</button>
      </div>
    </div>

    <FilterPanel :active-count="activeCount" @apply="apply" @clear="clear">
      <div class="col-12 col-md-6 col-xl-6">
        <label class="form-label">Tìm kiếm</label>
        <div class="input-group">
          <span class="input-group-text"><i class="bi bi-search" /></span>
          <input v-model="draft.search" class="form-control" placeholder="Tên nhà máy / khu vực / ngành" />
        </div>
      </div>
      <div class="col-12 col-md-6 col-xl-3">
        <label class="form-label">Khu vực</label>
        <input v-model="draft.area" class="form-control" />
      </div>
      <div class="col-12 col-md-6 col-xl-3">
        <label class="form-label">Trạng thái</label>
        <select v-model="draft.status" class="form-select" :class="{ 'is-empty': !draft.status }">
          <option value="">Tất cả</option>
          <option v-for="(s, k) in STATUS" :key="k" :value="k">{{ s.label }}</option>
        </select>
      </div>
    </FilterPanel>

    <DataTableCard
      :rows="filtered"
      :columns="columns"
      :loading="isLoading"
      entity="nhà máy"
      empty-text="Chưa có nhà máy."
      :default-sort="{ key: 'companyName', order: 'asc' }"
    >
      <template #cell-companyName="{ row }">
        <a href="#" class="gt-link" @click.prevent>{{ row.companyName }}</a>
        <div class="small text-muted fw-normal">{{ row.shortName }}</div>
      </template>
      <template #cell-status="{ row }">
        <span v-if="STATUS[row.status]" class="badge gt-status" :class="`gt-status-${STATUS[row.status].tone}`">
          {{ STATUS[row.status].label }}
        </span>
        <span v-else>—</span>
      </template>
    </DataTableCard>
  </div>
</template>
