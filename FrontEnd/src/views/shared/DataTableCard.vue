<script setup>
// Bảng dùng chung: sắp xếp, phân trang, chọn dòng. Dữ liệu (rows) do trang cha cung cấp.
import { computed, ref, watch } from 'vue'
import { canDelete } from '../../utils/auth.js'

const props = defineProps({
  rows: { type: Array, default: () => [] },
  // [{ key, label, sortable?, nowrap?, class? }]
  columns: { type: Array, required: true },
  loading: { type: Boolean, default: false },
  entity: { type: String, default: 'dòng' }, // dùng cho thông báo "Đã chọn N ..."
  title: { type: String, default: '' },
  emptyText: { type: String, default: 'Chưa có dữ liệu.' },
  defaultSort: { type: Object, default: () => ({ key: '', order: 'desc' }) },
  rowKey: { type: String, default: 'id' },
  clickable: { type: Boolean, default: false },
})

const page = ref(1)
const limit = ref(10)
const sort = ref({ ...props.defaultSort })
const selected = ref(new Set())

const sorted = computed(() => {
  const { key, order } = sort.value
  if (!key) return props.rows
  const dir = order === 'asc' ? 1 : -1
  return [...props.rows].sort((a, b) => {
    const va = a[key]
    const vb = b[key]
    if (typeof va === 'string' && typeof vb === 'string') {
      return va.localeCompare(vb, undefined, { numeric: true, sensitivity: 'base' }) * dir
    }
    return (va > vb ? 1 : va < vb ? -1 : 0) * dir
  })
})
const totalPages = computed(() => Math.max(1, Math.ceil(sorted.value.length / limit.value)))
const pageRows = computed(() => sorted.value.slice((page.value - 1) * limit.value, page.value * limit.value))
const pageNumbers = computed(() => {
  const total = totalPages.value
  const start = Math.max(1, Math.min(page.value - 2, total - 4))
  return Array.from({ length: Math.min(5, total) }, (_, i) => start + i)
})
const allPageSelected = computed(
  () => pageRows.value.length > 0 && pageRows.value.every((r) => selected.value.has(r[props.rowKey])),
)

// Khi bộ lọc đổi (rows đổi) -> về trang 1 và bỏ chọn
watch(() => props.rows, () => { page.value = 1; selected.value = new Set() })

function setSort(key) {
  sort.value = sort.value.key === key
    ? { key, order: sort.value.order === 'asc' ? 'desc' : 'asc' }
    : { key, order: 'asc' }
}
function toggleRow(id) {
  const s = new Set(selected.value)
  s.has(id) ? s.delete(id) : s.add(id)
  selected.value = s
}
function togglePage() {
  const s = new Set(selected.value)
  pageRows.value.forEach((r) => (allPageSelected.value ? s.delete(r[props.rowKey]) : s.add(r[props.rowKey])))
  selected.value = s
}
function goPage(p) { page.value = Math.min(Math.max(1, p), totalPages.value) }
function changeLimit() { page.value = 1; selected.value = new Set() }

defineExpose({ selected })
const emit = defineEmits(['delete-selected', 'row-click', 'view', 'edit', 'delete'])
</script>

<template>
  <section class="gt-card gt-table-card">
    <div class="gt-table-toolbar">
      <span class="fw-semibold text-secondary small">{{ title || (entity !== 'dòng' ? `Danh sách ${entity}` : 'Kết quả') }}</span>
      <select v-model.number="limit" class="form-select form-select-sm w-auto" @change="changeLimit">
        <option v-for="s in [10, 20, 50]" :key="s" :value="s">{{ s }} dòng/trang</option>
      </select>
    </div>

    <div v-if="selected.size" class="gt-bulkbar">
      <span>Đã chọn {{ selected.size }} {{ entity }}</span>
      <div class="d-flex gap-2">
        <button type="button" class="btn btn-sm btn-outline-secondary" @click="selected = new Set()">Bỏ chọn</button>
        <button type="button" class="btn btn-sm btn-danger" @click="emit('delete-selected', [...selected])">
          <i class="bi bi-trash me-1" />Xóa đã chọn
        </button>
      </div>
    </div>

    <div class="table-responsive">
      <table class="table gt-table align-middle mb-0">
        <thead>
          <tr>
            <th class="gt-col-check">
              <input type="checkbox" class="form-check-input" :checked="allPageSelected" title="Chọn tất cả trang này" @change="togglePage" />
            </th>
            <th
              v-for="col in columns"
              :key="col.key"
              :class="{ sortable: col.sortable }"
              @click="col.sortable && setSort(col.key)"
            >
              {{ col.label }}
              <i
                v-if="col.sortable"
                class="bi ms-1"
                :class="sort.key === col.key ? (sort.order === 'asc' ? 'bi-sort-up' : 'bi-sort-down') : 'bi-arrow-down-up opacity-25'"
              />
            </th>
            <!-- <th class="gt-col-actions" /> -->
          </tr>
        </thead>
        <tbody>
          <tr
            v-for="r in pageRows"
            :key="r[rowKey]"
            :class="{ 'table-active': selected.has(r[rowKey]), 'gt-row-clickable': clickable }"
            @click="clickable && emit('row-click', r)"
          >
            <td class="gt-col-check" @click.stop>
              <input type="checkbox" class="form-check-input" :checked="selected.has(r[rowKey])" @change="toggleRow(r[rowKey])" />
            </td>
            <td v-for="col in columns" :key="col.key" :class="{ nw: col.nowrap }">
              <slot :name="`cell-${col.key}`" :row="r">{{ r[col.key] ?? '—' }}</slot>
            </td>
            <!--
            <td class="text-nowrap gt-col-actions" @click.stop>
              <slot name="actions" :row="r">
                <button type="button" class="gt-row-btn" title="Sửa" @click="emit('edit', r)"><i class="bi bi-pencil-square" /></button>
                <button v-if="canDelete()" type="button" class="gt-row-btn text-danger" title="Xóa" @click="emit('delete', r)"><i class="bi bi-trash" /></button>
              </slot>
            </td>
            -->
          </tr>
          <tr v-if="!pageRows.length">
            <td :colspan="columns.length + 1" class="text-center text-muted py-5">
              <template v-if="loading">
                <span class="spinner-border spinner-border-sm text-success me-2" />Đang tải dữ liệu...
              </template>
              <template v-else>
                <i class="bi bi-inbox fs-3 d-block mb-1" />{{ emptyText }}
              </template>
            </td>
          </tr>
        </tbody>
      </table>
    </div>

    <div class="gt-table-footer">
      <span class="small text-muted">
        Hiển thị {{ sorted.length ? (page - 1) * limit + 1 : 0 }}–{{ Math.min(page * limit, sorted.length) }} / {{ sorted.length }}
      </span>
      <nav aria-label="Phân trang">
        <ul class="pagination pagination-sm gt-pagination mb-0">
          <li class="page-item" :class="{ disabled: page === 1 }">
            <button class="page-link" @click="goPage(page - 1)"><i class="bi bi-chevron-left" /></button>
          </li>
          <li v-for="n in pageNumbers" :key="n" class="page-item" :class="{ active: n === page }">
            <button class="page-link" @click="goPage(n)">{{ n }}</button>
          </li>
          <li class="page-item" :class="{ disabled: page === totalPages }">
            <button class="page-link" @click="goPage(page + 1)"><i class="bi bi-chevron-right" /></button>
          </li>
        </ul>
      </nav>
    </div>
  </section>
</template>

<style scoped>
.gt-row-clickable {
  cursor: pointer;
}
</style>
