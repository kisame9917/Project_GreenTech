import { createRouter, createWebHistory } from 'vue-router'
import MainLayout from '../layouts/MainLayout.vue'
import LoginView from '../views/auth/LoginView.vue'
import { isAdmin, isAuthenticated } from '../utils/auth.js'

const DashboardView = () => import('../views/dashboard/DashboardView.vue')
const ReportsView = () => import('../views/reports/ReportsView.vue')
const PeopleListView = () => import('../views/people/PeopleListView.vue')
const ProjectsView = () => import('../views/projects/ProjectsView.vue')
const FactoriesView = () => import('../views/factories/FactoriesView.vue')
const AccountsView = () => import('../views/settings/AccountsView.vue')

const routes = [
  {
    path: '/login',
    name: 'login',
    component: LoginView,
    meta: { public: true },
  },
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
      {
        path: 'settings',
        name: 'settings',
        component: AccountsView,
        props: { title: 'Cài đặt' },
        meta: { adminOnly: true },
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

router.beforeEach((to) => {
  const loggedIn = isAuthenticated()
  if (!to.meta.public && !loggedIn) {
    return { name: 'login', query: { redirect: to.fullPath } }
  }
  if (to.name === 'login' && loggedIn) {
    return { name: 'dashboard' }
  }
  if (to.meta.adminOnly && !isAdmin()) {
    return { name: 'dashboard' }
  }
  return true
})

export default router
