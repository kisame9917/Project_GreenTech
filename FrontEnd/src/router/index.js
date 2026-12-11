import { createRouter, createWebHistory } from 'vue-router'
import MainLayout from '../layouts/MainLayout.vue'
import PlaceholderView from '../views/PlaceholderView.vue'

const routes = [
  {
    path: '/',
    component: MainLayout,
    redirect: '/dashboard',
    children: [
      {
        path: 'dashboard',
        name: 'dashboard',
        component: PlaceholderView,
        props: { title: 'Dashboard', icon: 'bi-house-door' },
      },
      {
        path: 'reports',
        name: 'reports',
        component: PlaceholderView,
        props: { title: 'Thống kê', icon: 'bi-bar-chart-line' },
      },
      {
        path: 'candidates',
        name: 'candidates',
        component: PlaceholderView,
        props: { title: 'Ứng viên', icon: 'bi-person-badge' },
      },
      {
        path: 'workers',
        name: 'workers',
        component: PlaceholderView,
        props: { title: 'Công nhân', icon: 'bi-people' },
      },
      {
        path: 'candidate-projects',
        name: 'candidate-projects',
        component: PlaceholderView,
        props: { title: 'Dự án ứng viên', icon: 'bi-folder2-open' },
      },
      {
        path: 'worker-projects',
        name: 'worker-projects',
        component: PlaceholderView,
        props: { title: 'Dự án công nhân', icon: 'bi-briefcase' },
      },
      {
        path: 'factories',
        name: 'factories',
        component: PlaceholderView,
        props: { title: 'Nhà máy', icon: 'bi-building' },
      },
    ],
  },
  {
    path: '/:pathMatch(.*)*',
    redirect: '/dashboard',
  },
]

const router = createRouter({
  history: createWebHistory(),
  routes,
})

export default router
