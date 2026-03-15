<template>
  <div class="permission-container">
    <div class="page-header">
      <h2>权限管理</h2>
      <el-button type="primary" @click="handleAdd">
        <el-icon><Plus /></el-icon>
        新增权限
      </el-button>
    </div>

    <el-table :data="permissionList" border style="width: 100%">
      <el-table-column prop="id" label="ID" width="80" />
      <el-table-column prop="permission_name" label="权限名称" width="150" />
      <el-table-column prop="permission_code" label="权限编码" width="200" />
      <el-table-column prop="description" label="权限描述" width="300" />
      <el-table-column prop="created_at" label="创建时间" width="180" />
      <el-table-column label="操作" width="200" fixed="right">
        <template #default="{ row }">
          <el-button link type="primary" size="small" @click="handleEdit(row)">
            编辑
          </el-button>
          <el-button link type="danger" size="small" @click="handleDelete(row)">
            删除
          </el-button>
        </template>
      </el-table-column>
    </el-table>

    <el-pagination
      v-model:current-page="pagination.page"
      v-model:page-size="pagination.pageSize"
      :page-sizes="[10, 20, 50, 100]"
      :total="pagination.total"
      layout="total, sizes, prev, pager, next, jumper"
      @size-change="handleSizeChange"
      @current-change="handleCurrentChange"
      style="margin-top: 20px; justify-content: flex-end;"
    />

    <el-dialog
      v-model="dialogVisible"
      :title="dialogTitle"
      width="500px"
      @close="handleDialogClose"
    >
      <el-form :model="permissionForm" :rules="rules" ref="permissionFormRef" label-width="100px">
        <el-form-item label="权限名称" prop="permission_name">
          <el-input v-model="permissionForm.permission_name" placeholder="请输入权限名称" />
        </el-form-item>
        <el-form-item label="权限编码" prop="permission_code">
          <el-input v-model="permissionForm.permission_code" placeholder="请输入权限编码" />
        </el-form-item>
        <el-form-item label="权限描述" prop="description">
          <el-input v-model="permissionForm.description" type="textarea" placeholder="请输入权限描述" />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="dialogVisible = false">取消</el-button>
        <el-button type="primary" @click="handleSubmit" :loading="submitting">
          确定
        </el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup>
import { ref, reactive, onMounted } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import { Plus } from '@element-plus/icons-vue'
import { getPermissionList, createPermission, updatePermission, deletePermission } from '@/api/permission'

const permissionList = ref([])
const dialogVisible = ref(false)
const dialogTitle = ref('新增权限')
const permissionFormRef = ref(null)
const submitting = ref(false)

const pagination = reactive({
  page: 1,
  pageSize: 10,
  total: 0
})

const permissionForm = reactive({
  id: null,
  permission_name: '',
  permission_code: '',
  description: ''
})

const rules = {
  permission_name: [
    { required: true, message: '请输入权限名称', trigger: 'blur' },
    { min: 2, max: 50, message: '长度在 2 到 50 个字符', trigger: 'blur' }
  ],
  permission_code: [
    { required: true, message: '请输入权限编码', trigger: 'blur' },
    { min: 2, max: 100, message: '长度在 2 到 100 个字符', trigger: 'blur' }
  ]
}

const loadPermissions = async () => {
  try {
    const res = await getPermissionList({
      page: pagination.page,
      page_size: pagination.pageSize
    })
    permissionList.value = res.data.list
    pagination.total = res.data.total
  } catch (error) {
    console.error('加载权限列表失败:', error)
  }
}

const handleAdd = () => {
  dialogTitle.value = '新增权限'
  Object.assign(permissionForm, {
    id: null,
    permission_name: '',
    permission_code: '',
    description: ''
  })
  dialogVisible.value = true
}

const handleEdit = (row) => {
  dialogTitle.value = '编辑权限'
  Object.assign(permissionForm, {
    id: row.id,
    permission_name: row.permission_name,
    permission_code: row.permission_code,
    description: row.description
  })
  dialogVisible.value = true
}

const handleDelete = (row) => {
  ElMessageBox.confirm(
    `确定要删除权限 "${row.permission_name}" 吗?`,
    '提示',
    {
      confirmButtonText: '确定',
      cancelButtonText: '取消',
      type: 'warning'
    }
  ).then(async () => {
    try {
      await deletePermission(row.id)
      ElMessage.success('删除成功')
      loadPermissions()
    } catch (error) {
      ElMessage.error('删除失败')
    }
  })
}

const handleSubmit = async () => {
  if (!permissionFormRef.value) return
  
  await permissionFormRef.value.validate(async (valid) => {
    if (valid) {
      submitting.value = true
      try {
        if (permissionForm.id) {
          await updatePermission(permissionForm.id, permissionForm)
          ElMessage.success('更新成功')
        } else {
          await createPermission(permissionForm)
          ElMessage.success('创建成功')
        }
        dialogVisible.value = false
        loadPermissions()
      } catch (error) {
        ElMessage.error('操作失败')
      } finally {
        submitting.value = false
      }
    }
  })
}

const handleDialogClose = () => {
  dialogVisible.value = false
  if (permissionFormRef.value) {
    permissionFormRef.value.resetFields()
  }
}

const handleSizeChange = (val) => {
  pagination.pageSize = val
  loadPermissions()
}

const handleCurrentChange = (val) => {
  pagination.page = val
  loadPermissions()
}

onMounted(() => {
  loadPermissions()
})
</script>

<style scoped>
.permission-container {
  padding: 20px;
}

.page-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 20px;
}

.page-header h2 {
  margin: 0;
  font-size: 18px;
  font-weight: bold;
}
</style>
