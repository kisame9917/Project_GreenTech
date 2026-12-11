<script setup>
import { ref } from 'vue'
import { RouterView } from 'vue-router'
import Sidebar from './Sidebar.vue'
import Header from './Header.vue'
import './layout.css'

const sidebarOpen = ref(false)
</script>

<template>
  <div class="gt-shell d-flex">
    <Sidebar :open="sidebarOpen" @close="sidebarOpen = false" />

    <div class="d-flex flex-column flex-grow-1 min-w-0">
      <Header @toggle-sidebar="sidebarOpen = !sidebarOpen" />

      <main class="gt-main">
        <div class="container-fluid px-0">
          <RouterView />
        </div>
      </main>
    </div>
  </div>
</template>
