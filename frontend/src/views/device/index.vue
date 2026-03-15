<template>
  <div class="device-container">
    <el-tabs v-model="activeTab">
      <el-tab-pane label="SIP设备" name="sip">
        <div class="page-header">
          <h2>SIP设备管理</h2>
          <el-button type="primary" @click="handleAddSip">
            <el-icon><Plus /></el-icon>
            新增设备
          </el-button>
        </div>

        <el-table :data="sipDevices" border style="width: 100%">
          <el-table-column prop="id" label="ID" width="80" />
          <el-table-column prop="device_name" label="设备名称" width="150" />
          <el-table-column prop="sip_number" label="SIP号码" width="120" />
          <el-table-column prop="ip_address" label="IP地址" width="150" />
          <el-table-column prop="port" label="端口" width="80" />
          <el-table-column prop="status" label="状态" width="80">
            <template #default="{ row }">
              <el-tag :type="row.status === 1 ? 'success' : 'danger'">
                {{ row.status === 1 ? '在线' : '离线' }}
              </el-tag>
            </template>
          </el-table-column>
          <el-table-column prop="last_heartbeat" label="最后心跳" width="180" />
          <el-table-column label="操作" width="200" fixed="right">
            <template #default="{ row }">
              <el-button link type="primary" size="small" @click="handleEditSip(row)">
                编辑
              </el-button>
              <el-button link type="danger" size="small" @click="handleDeleteSip(row)">
                删除
              </el-button>
            </template>
          </el-table-column>
        </el-table>

        <el-pagination
          v-model:current-page="sipPagination.page"
          v-model:page-size="sipPagination.pageSize"
          :page-sizes="[10, 20, 50, 100]"
          :total="sipPagination.total"
          layout="total, sizes, prev, pager, next, jumper"
          @size-change="handleSipSizeChange"
          @current-change="handleSipCurrentChange"
          style="margin-top: 20px; justify-content: flex-end;"
        />
      </el-tab-pane>

      <el-tab-pane label="GB28181设备" name="gb">
        <div class="page-header">
          <h2>GB28181设备管理</h2>
          <el-button type="primary" @click="handleAddGb">
            <el-icon><Plus /></el-icon>
            新增设备
          </el-button>
        </div>

        <el-table :data="gbDevices" border style="width: 100%">
          <el-table-column prop="id" label="ID" width="80" />
          <el-table-column prop="device_id" label="设备ID" width="150" />
          <el-table-column prop="device_name" label="设备名称" width="150" />
          <el-table-column prop="manufacturer" label="厂商" width="100" />
          <el-table-column prop="model" label="型号" width="100" />
          <el-table-column prop="ip_address" label="IP地址" width="150" />
          <el-table-column prop="port" label="端口" width="80" />
          <el-table-column prop="status" label="状态" width="80">
            <template #default="{ row }">
              <el-tag :type="row.status === 1 ? 'success' : 'danger'">
                {{ row.status === 1 ? '在线' : '离线' }}
              </el-tag>
            </template>
          </el-table-column>
          <el-table-column label="操作" width="200" fixed="right">
            <template #default="{ row }">
              <el-button link type="primary" size="small" @click="handleEditGb(row)">
                编辑
              </el-button>
              <el-button link type="danger" size="small" @click="handleDeleteGb(row)">
                删除
              </el-button>
            </template>
          </el-table-column>
        </el-table>

        <el-pagination
          v-model:current-page="gbPagination.page"
          v-model:page-size="gbPagination.pageSize"
          :page-sizes="[10, 20, 50, 100]"
          :total="gbPagination.total"
          layout="total, sizes, prev, pager, next, jumper"
          @size-change="handleGbSizeChange"
          @current-change="handleGbCurrentChange"
          style="margin-top: 20px; justify-content: flex-end;"
        />
      </el-tab-pane>
    </el-tabs>

    <el-dialog
      v-model="sipDialogVisible"
      :title="sipDialogTitle"
      width="500px"
      @close="handleSipDialogClose"
    >
      <el-form :model="sipForm" :rules="sipRules" ref="sipFormRef" label-width="100px">
        <el-form-item label="设备名称" prop="device_name">
          <el-input v-model="sipForm.device_name" placeholder="请输入设备名称" />
        </el-form-item>
        <el-form-item label="SIP号码" prop="sip_number">
          <el-input v-model="sipForm.sip_number" placeholder="请输入SIP号码" />
        </el-form-item>
        <el-form-item label="SIP密码" prop="sip_password">
          <el-input v-model="sipForm.sip_password" type="password" placeholder="请输入SIP密码" />
        </el-form-item>
        <el-form-item label="IP地址" prop="ip_address">
          <el-input v-model="sipForm.ip_address" placeholder="请输入IP地址" />
        </el-form-item>
        <el-form-item label="端口" prop="port">
          <el-input-number v-model="sipForm.port" :min="1" :max="65535" placeholder="请输入端口" />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="sipDialogVisible = false">取消</el-button>
        <el-button type="primary" @click="handleSipSubmit" :loading="submitting">
          确定
        </el-button>
      </template>
    </el-dialog>

    <el-dialog
      v-model="gbDialogVisible"
      :title="gbDialogTitle"
      width="500px"
      @close="handleGbDialogClose"
    >
      <el-form :model="gbForm" :rules="gbRules" ref="gbFormRef" label-width="100px">
        <el-form-item label="设备ID" prop="device_id">
          <el-input v-model="gbForm.device_id" placeholder="请输入设备ID" />
        </el-form-item>
        <el-form-item label="设备名称" prop="device_name">
          <el-input v-model="gbForm.device_name" placeholder="请输入设备名称" />
        </el-form-item>
        <el-form-item label="厂商" prop="manufacturer">
          <el-input v-model="gbForm.manufacturer" placeholder="请输入厂商" />
        </el-form-item>
        <el-form-item label="型号" prop="model">
          <el-input v-model="gbForm.model" placeholder="请输入型号" />
        </el-form-item>
        <el-form-item label="IP地址" prop="ip_address">
          <el-input v-model="gbForm.ip_address" placeholder="请输入IP地址" />
        </el-form-item>
        <el-form-item label="端口" prop="port">
          <el-input-number v-model="gbForm.port" :min="1" :max="65535" placeholder="请输入端口" />
        </el-form-item>
        <el-form-item label="用户名" prop="username">
          <el-input v-model="gbForm.username" placeholder="请输入用户名" />
        </el-form-item>
        <el-form-item label="密码" prop="password">
          <el-input v-model="gbForm.password" type="password" placeholder="请输入密码" />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="gbDialogVisible = false">取消</el-button>
        <el-button type="primary" @click="handleGbSubmit" :loading="submitting">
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
import { getSipDevices, createSipDevice, updateSipDevice, deleteSipDevice } from '@/api/device'
import { getGBDevices, createGBDevice, updateGBDevice, deleteGBDevice } from '@/api/device'

const activeTab = ref('sip')
const sipDevices = ref([])
const gbDevices = ref([])
const sipDialogVisible = ref(false)
const gbDialogVisible = ref(false)
const sipDialogTitle = ref('新增SIP设备')
const gbDialogTitle = ref('新增GB28181设备')
const sipFormRef = ref(null)
const gbFormRef = ref(null)
const submitting = ref(false)

const sipPagination = reactive({
  page: 1,
  pageSize: 10,
  total: 0
})

const gbPagination = reactive({
  page: 1,
  pageSize: 10,
  total: 0
})

const sipForm = reactive({
  id: null,
  device_name: '',
  sip_number: '',
  sip_password: '',
  ip_address: '',
  port: 5060
})

const gbForm = reactive({
  id: null,
  device_id: '',
  device_name: '',
  manufacturer: '',
  model: '',
  ip_address: '',
  port: 37200,
  username: '',
  password: ''
})

const sipRules = {
  device_name: [
    { required: true, message: '请输入设备名称', trigger: 'blur' }
  ],
  sip_number: [
    { required: true, message: '请输入SIP号码', trigger: 'blur' }
  ],
  ip_address: [
    { required: true, message: '请输入IP地址', trigger: 'blur' }
  ]
}

const gbRules = {
  device_id: [
    { required: true, message: '请输入设备ID', trigger: 'blur' }
  ],
  device_name: [
    { required: true, message: '请输入设备名称', trigger: 'blur' }
  ],
  ip_address: [
    { required: true, message: '请输入IP地址', trigger: 'blur' }
  ]
}

const loadSipDevices = async () => {
  try {
    const res = await getSipDevices({
      page: sipPagination.page,
      page_size: sipPagination.pageSize
    })
    sipDevices.value = res.data.list
    sipPagination.total = res.data.total
  } catch (error) {
    console.error('加载SIP设备失败:', error)
  }
}

const loadGbDevices = async () => {
  try {
    const res = await getGBDevices({
      page: gbPagination.page,
      page_size: gbPagination.pageSize
    })
    gbDevices.value = res.data.list
    gbPagination.total = res.data.total
  } catch (error) {
    console.error('加载GB28181设备失败:', error)
  }
}

const handleAddSip = () => {
  sipDialogTitle.value = '新增SIP设备'
  Object.assign(sipForm, {
    id: null,
    device_name: '',
    sip_number: '',
    sip_password: '',
    ip_address: '',
    port: 5060
  })
  sipDialogVisible.value = true
}

const handleEditSip = (row) => {
  sipDialogTitle.value = '编辑SIP设备'
  Object.assign(sipForm, row)
  sipDialogVisible.value = true
}

const handleDeleteSip = (row) => {
  ElMessageBox.confirm(
    `确定要删除设备 "${row.device_name}" 吗?`,
    '提示',
    {
      confirmButtonText: '确定',
      cancelButtonText: '取消',
      type: 'warning'
    }
  ).then(async () => {
    try {
      await deleteSipDevice(row.id)
      ElMessage.success('删除成功')
      loadSipDevices()
    } catch (error) {
      ElMessage.error('删除失败')
    }
  })
}

const handleSipSubmit = async () => {
  if (!sipFormRef.value) return
  
  await sipFormRef.value.validate(async (valid) => {
    if (valid) {
      submitting.value = true
      try {
        if (sipForm.id) {
          await updateSipDevice(sipForm.id, sipForm)
          ElMessage.success('更新成功')
        } else {
          await createSipDevice(sipForm)
          ElMessage.success('创建成功')
        }
        sipDialogVisible.value = false
        loadSipDevices()
      } catch (error) {
        ElMessage.error('操作失败')
      } finally {
        submitting.value = false
      }
    }
  })
}

const handleSipDialogClose = () => {
  sipDialogVisible.value = false
  if (sipFormRef.value) {
    sipFormRef.value.resetFields()
  }
}

const handleAddGb = () => {
  gbDialogTitle.value = '新增GB28181设备'
  Object.assign(gbForm, {
    id: null,
    device_id: '',
    device_name: '',
    manufacturer: '',
    model: '',
    ip_address: '',
    port: 37200,
    username: '',
    password: ''
  })
  gbDialogVisible.value = true
}

const handleEditGb = (row) => {
  gbDialogTitle.value = '编辑GB28181设备'
  Object.assign(gbForm, row)
  gbDialogVisible.value = true
}

const handleDeleteGb = (row) => {
  ElMessageBox.confirm(
    `确定要删除设备 "${row.device_name}" 吗?`,
    '提示',
    {
      confirmButtonText: '确定',
      cancelButtonText: '取消',
      type: 'warning'
    }
  ).then(async () => {
    try {
      await deleteGBDevice(row.id)
      ElMessage.success('删除成功')
      loadGbDevices()
    } catch (error) {
      ElMessage.error('删除失败')
    }
  })
}

const handleGbSubmit = async () => {
  if (!gbFormRef.value) return
  
  await gbFormRef.value.validate(async (valid) => {
    if (valid) {
      submitting.value = true
      try {
        if (gbForm.id) {
          await updateGBDevice(gbForm.id, gbForm)
          ElMessage.success('更新成功')
        } else {
          await createGBDevice(gbForm)
          ElMessage.success('创建成功')
        }
        gbDialogVisible.value = false
        loadGbDevices()
      } catch (error) {
        ElMessage.error('操作失败')
      } finally {
        submitting.value = false
      }
    }
  })
}

const handleGbDialogClose = () => {
  gbDialogVisible.value = false
  if (gbFormRef.value) {
    gbFormRef.value.resetFields()
  }
}

const handleSipSizeChange = (val) => {
  sipPagination.pageSize = val
  loadSipDevices()
}

const handleSipCurrentChange = (val) => {
  sipPagination.page = val
  loadSipDevices()
}

const handleGbSizeChange = (val) => {
  gbPagination.pageSize = val
  loadGbDevices()
}

const handleGbCurrentChange = (val) => {
  gbPagination.page = val
  loadGbDevices()
}

onMounted(() => {
  loadSipDevices()
  loadGbDevices()
})
</script>

<style scoped>
.device-container {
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
