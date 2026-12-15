import { createRouter, createWebHistory } from 'vue-router'
import MainLayout from '../layouts/MainLayout.vue'
import PlaceholderView from '../views/PlaceholderView.vue'
import DashboardView from '../views/dashboard/DashboardView.vue'
import ReportsView from '../views/reports/ReportsView.vue'
import PeopleListView from '../views/people/PeopleListView.vue'
import ProjectsView from '../views/projects/ProjectsView.vue'
import FactoriesView from '../views/factories/FactoriesView.vue'

const routes = [
  {
    path: '/',
    component: MainLayout,
    redirect: '/dashboard',
    children: [
      {
        path: 'dashboard',
        name: 'dashboard',
        component: DashboardView,
        props: { title: 'Dashboard' },
      },
      {
        path: 'reports',
        name: 'reports',
        component: ReportsView,
        props: { title: 'Thống kê' },
      },
      {
        path: 'candidates',
        name: 'candidates',
        component: PeopleListView,
        props: { title: 'Ứng viên' },
      },
      {
        path: 'workers',
        name: 'workers',
        component: PeopleListView,
        props: { title: 'Công nhân' },
      },
      {
        path: 'candidate-projects',
        name: 'candidate-projects',
        component: ProjectsView,
        props: { title: 'Dự án ứng viên', projectType: 'candidate' },
      },
      {
        path: 'worker-projects',
        name: 'worker-projects',
        component: ProjectsView,
        props: { title: 'Dự án công nhân', projectType: 'worker' },
      },
      {
        path: 'factories',
        name: 'factories',
        component: FactoriesView,
        props: { title: 'Nhà máy' },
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
