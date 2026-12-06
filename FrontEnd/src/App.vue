<script setup>
import { ref } from 'vue'

const projectName = ref('Project GreenTech')
</script>

<template>
  <div class="container py-5">
    <div class="p-5 mb-4 bg-light rounded-3 border">
      <div class="container-fluid py-3">
        <h1 class="display-5 fw-bold text-success">
          <i class="bi bi-leaf me-2"></i>{{ projectName }}
        </h1>
        <p class="col-md-8 fs-5 text-secondary">
          Vue 3 (Composition API) + Vite + Bootstrap 5 đã sẵn sàng.
        </p>
      </div>
    </div>
  </div>
</template>
