<script setup>
import { onBeforeUnmount, onMounted, ref, watch } from 'vue'
import { RouterView, useRoute } from 'vue-router'
import Sidebar from './Sidebar.vue'
import Header from './Header.vue'
import './layout.css'

const DESKTOP_QUERY = '(min-width: 992px)'
const STORAGE_KEY = 'gt.sidebar.collapsed'

const route = useRoute()
const isDesktop = ref(true)
const collapsed = ref(localStorage.getItem(STORAGE_KEY) === '1')
const mobileOpen = ref(false)

let mql = null
function syncViewport() {
  isDesktop.value = mql.matches
  if (isDesktop.value) mobileOpen.value = false
}

function toggleSidebar() {
  if (isDesktop.value) {
    collapsed.value = !collapsed.value
  } else {
    mobileOpen.value = !mobileOpen.value
  }
}

function onKeydown(e) {
  if (e.key === 'Escape') mobileOpen.value = false
}

watch(collapsed, (v) => localStorage.setItem(STORAGE_KEY, v ? '1' : '0'))
watch(() => route.fullPath, () => { mobileOpen.value = false })

onMounted(() => {
  mql = window.matchMedia(DESKTOP_QUERY)
  syncViewport()
  mql.addEventListener('change', syncViewport)
  document.addEventListener('keydown', onKeydown)
})

onBeforeUnmount(() => {
  mql?.removeEventListener('change', syncViewport)
  document.removeEventListener('keydown', onKeydown)
})
</script>

<template>
  <div
    class="gt-shell"
    :class="{ 'is-collapsed': isDesktop && collapsed, 'is-mobile-open': !isDesktop && mobileOpen }"
  >
    <Sidebar
      :collapsed="isDesktop && collapsed"
      :mobile-open="!isDesktop && mobileOpen"
      @close="mobileOpen = false"
    />

    <div class="gt-body">
      <Header
        :sidebar-expanded="isDesktop ? !collapsed : mobileOpen"
        @toggle-sidebar="toggleSidebar"
      />

      <main class="gt-main">
        <RouterView v-slot="{ Component }">
          <component :is="Component" :key="route.path" />
        </RouterView>
      </main>
    </div>
  </div>
</template>

