<template>
  <div class="record-container">
    <el-row :gutter="20">
      <el-col :span="12">
        <el-card class="plan-card">
          <template #header>
            <div class="card-header">
              <span>录像计划</span>
              <el-button type="primary" @click="handleAddPlan">
                <el-icon><Plus /></el-icon>
                新增计划
              </el-button>
            </div>
          </template>
          
          <el-table :data="recordPlans" border style="width: 100%">
            <el-table-column prop="id" label="ID" width="80" />
            <el-table-column prop="plan_name" label="计划名称" width="150" />
            <el-table-column prop="channel_id" label="通道ID" width="120" />
            <el-table-column prop="record_type" label="录像类型" width="100">
              <template #default="{ row }">
                <el-tag :type="row.record_type === 0 ? 'primary' : row.record_type === 1 ? 'success' : 'warning'">
                  {{ row.record_type === 0 ? '定时' : row.record_type === 1 ? '移动侦测' : '报警' }}
                </el-tag>
              </template>
            </el-table-column>
            <el-table-column prop="start_time" label="开始时间" width="100" />
            <el-table-column prop="end_time" label="结束时间" width="100" />
            <el-table-column prop="week_days" label="星期" width="150" />
            <el-table-column prop="status" label="状态" width="80">
              <template #default="{ row }">
                <el-tag :type="row.status === 1 ? 'success' : 'danger'">
                  {{ row.status === 1 ? '启用' : '禁用' }}
                </el-tag>
              </template>
            </el-table-column>
            <el-table-column label="操作" width="200" fixed="right">
              <template #default="{ row }">
                <el-button link type="primary" size="small" @click="handleEditPlan(row)">
                  编辑
                </el-button>
                <el-button link type="danger" size="small" @click="handleDeletePlan(row)">
                  删除
                </el-button>
              </template>
            </el-table-column>
          </el-table>

          <el-pagination
            v-model:current-page="planPagination.page"
            v-model:page-size="planPagination.pageSize"
            :page-sizes="[10, 20, 50, 100]"
            :total="planPagination.total"
            layout="total, sizes, prev, pager, next, jumper"
            @size-change="handlePlanSizeChange"
            @current-change="handlePlanCurrentChange"
            style="margin-top: 20px; justify-content: flex-end;"
          />
        </el-card>
      </el-col>
      
      <el-col :span="12">
        <el-card class="file-card" style="margin-top: 20px;">
          <template #header>
            <div class="card-header">
              <span>录像文件</span>
              <el-input
                v-model="searchKeyword"
                placeholder="搜索文件"
                style="width: 200px;"
                clearable
              />
            </div>
          </template>
          
          <el-table :data="recordFiles" border style="width: 100%">
            <el-table-column prop="id" label="ID" width="80" />
            <el-table-column prop="channel_id" label="通道ID" width="120" />
            <el-table-column prop="file_name" label="文件名" width="200" />
            <el-table-column prop="file_size" label="文件大小" width="100">
              <template #default="{ row }">
                {{ formatFileSize(row.file_size) }}
              </template>
            </el-table-column>
            <el-table-column prop="start_time" label="开始时间" width="180" />
            <el-table-column prop="duration" label="时长(秒)" width="100" />
            <el-table-column prop="file_type" label="文件类型" width="100" />
            <el-table-column label="操作" width="200" fixed="right">
              <template #default="{ row }">
                <el-button link type="primary" size="small" @click="handlePlay(row)">
                  播放
                </el-button>
                <el-button link type="success" size="small" @click="handleDownload(row)">
                  下载
                </el-button>
                <el-button link type="danger" size="small" @click="handleDeleteFile(row)">
                  删除
                </el-button>
              </template>
            </el-table-column>
          </el-table>

          <el-pagination
            v-model:current-page="filePagination.page"
            v-model:page-size="filePagination.pageSize"
            :page-sizes="[10, 20, 50, 100]"
            :total="filePagination.total"
            layout="total, sizes, prev, pager, next, jumper"
            @size-change="handleFileSizeChange"
            @current-change="handleFileCurrentChange"
            style="margin-top: 20px; justify-content: flex-end;"
          />
        </el-card>
      </el-col>
    </el-row>

    <el-dialog
      v-model="planDialogVisible"
      :title="planDialogTitle"
      width="500px"
      @close="handlePlanDialogClose"
    >
      <el-form :model="planForm" :rules="planRules" ref="planFormRef" label-width="100px">
        <el-form-item label="计划名称" prop="plan_name">
          <el-input v-model="planForm.plan_name" placeholder="请输入计划名称" />
        </el-form-item>
        <el-form-item label="通道ID" prop="channel_id">
          <el-input v-model="planForm.channel_id" placeholder="请输入通道ID" />
        </el-form-item>
        <el-form-item label="录像类型" prop="record_type">
          <el-select v-model="planForm.record_type" placeholder="请选择录像类型">
            <el-option label="定时录像" :value="0" />
            <el-option label="移动侦测" :value="1" />
            <el-option label="报警录像" :value="2" />
          </el-select>
        </el-form-item>
        <el-form-item label="开始时间" prop="start_time">
          <el-time-picker
            v-model="planForm.start_time"
            placeholder="选择开始时间"
            value-format="HH:mm:ss"
          />
        </el-form-item>
        <el-form-item label="结束时间" prop="end_time">
          <el-time-picker
            v-model="planForm.end_time"
            placeholder="选择结束时间"
            value-format="HH:mm:ss"
          />
        </el-form-item>
        <el-form-item label="星期" prop="week_days">
          <el-checkbox-group v-model="planForm.week_days">
            <el-checkbox label="周一" :value="1" />
            <el-checkbox label="周二" :value="2" />
            <el-checkbox label="周三" :value="3" />
            <el-checkbox label="周四" :value="4" />
            <el-checkbox label="周五" :value="5" />
            <el-checkbox label="周六" :value="6" />
            <el-checkbox label="周日" :value="7" />
          </el-checkbox-group>
        </el-form-item>
        <el-form-item label="状态" prop="status">
          <el-switch v-model="planForm.status" :active-value="1" :inactive-value="0" />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="planDialogVisible = false">取消</el-button>
        <el-button type="primary" @click="handlePlanSubmit" :loading="submitting">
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
import { getRecordPlans, createRecordPlan, updateRecordPlan, deleteRecordPlan } from '@/api/record'
import { getRecordFiles, deleteRecordFile } from '@/api/record'

const recordPlans = ref([])
const recordFiles = ref([])
const planDialogVisible = ref(false)
const planDialogTitle = ref('新增录像计划')
const planFormRef = ref(null)
const submitting = ref(false)
const searchKeyword = ref('')

const planPagination = reactive({
  page: 1,
  pageSize: 10,
  total: 0
})

const filePagination = reactive({
  page: 1,
  pageSize: 10,
  total: 0
})

const planForm = reactive({
  id: null,
  plan_name: '',
  channel_id: '',
  record_type: 0,
  start_time: '',
  end_time: '',
  week_days: [],
  status: 1
})

const planRules = {
  plan_name: [
    { required: true, message: '请输入计划名称', trigger: 'blur' }
  ],
  channel_id: [
    { required: true, message: '请输入通道ID', trigger: 'blur' }
  ],
  record_type: [
    { required: true, message: '请选择录像类型', trigger: 'change' }
  ],
  start_time: [
    { required: true, message: '请选择开始时间', trigger: 'change' }
  ],
  end_time: [
    { required: true, message: '请选择结束时间', trigger: 'change' }
  ],
  week_days: [
    { required: true, message: '请选择星期', trigger: 'change' }
  ]
}

const loadRecordPlans = async () => {
  try {
    const res = await getRecordPlans({
      page: planPagination.page,
      page_size: planPagination.pageSize
    })
    recordPlans.value = res.data.list
    planPagination.total = res.data.total
  } catch (error) {
    console.error('加载录像计划失败:', error)
  }
}

const loadRecordFiles = async () => {
  try {
    const res = await getRecordFiles({
      page: filePagination.page,
      page_size: filePagination.pageSize
    })
    recordFiles.value = res.data.list
    filePagination.total = res.data.total
  } catch (error) {
    console.error('加载录像文件失败:', error)
  }
}

const handleAddPlan = () => {
  planDialogTitle.value = '新增录像计划'
  Object.assign(planForm, {
    id: null,
    plan_name: '',
    channel_id: '',
    record_type: 0,
    start_time: '',
    end_time: '',
    week_days: [],
    status: 1
  })
  planDialogVisible.value = true
}

const handleEditPlan = (row) => {
  planDialogTitle.value = '编辑录像计划'
  Object.assign(planForm, row)
  planDialogVisible.value = true
}

const handleDeletePlan = (row) => {
  ElMessageBox.confirm(
    `确定要删除计划 "${row.plan_name}" 吗?`,
    '提示',
    {
      confirmButtonText: '确定',
      cancelButtonText: '取消',
      type: 'warning'
    }
  ).then(async () => {
    try {
      await deleteRecordPlan(row.id)
      ElMessage.success('删除成功')
      loadRecordPlans()
    } catch (error) {
      ElMessage.error('删除失败')
    }
  })
}

const handlePlanSubmit = async () => {
  if (!planFormRef.value) return
  
  await planFormRef.value.validate(async (valid) => {
    if (valid) {
      submitting.value = true
      try {
        if (planForm.id) {
          await updateRecordPlan(planForm.id, planForm)
          ElMessage.success('更新成功')
        } else {
          await createRecordPlan(planForm)
          ElMessage.success('创建成功')
        }
        planDialogVisible.value = false
        loadRecordPlans()
      } catch (error) {
        ElMessage.error('操作失败')
      } finally {
        submitting.value = false
      }
    }
  })
}

const handlePlanDialogClose = () => {
  planDialogVisible.value = false
  if (planFormRef.value) {
    planFormRef.value.resetFields()
  }
}

const handlePlay = (row) => {
  ElMessage.success(`播放录像: ${row.file_name}`)
}

const handleDownload = (row) => {
  ElMessage.success(`下载录像: ${row.file_name}`)
}

const handleDeleteFile = (row) => {
  ElMessageBox.confirm(
    `确定要删除文件 "${row.file_name}" 吗?`,
    '提示',
    {
      confirmButtonText: '确定',
      cancelButtonText: '取消',
      type: 'warning'
    }
  ).then(async () => {
    try {
      await deleteRecordFile(row.id)
      ElMessage.success('删除成功')
      loadRecordFiles()
    } catch (error) {
      ElMessage.error('删除失败')
    }
  })
}

const formatFileSize = (bytes) => {
  if (bytes === 0) return '0 B'
  const k = 1024
  const sizes = ['B', 'KB', 'MB', 'GB']
  const i = Math.floor(Math.log(bytes) / Math.log(k))
  const size = bytes / Math.pow(k, i)
  return Math.round(size * 100) / 100 + ' ' + sizes[i]
}

const handlePlanSizeChange = (val) => {
  planPagination.pageSize = val
  loadRecordPlans()
}

const handlePlanCurrentChange = (val) => {
  planPagination.page = val
  loadRecordPlans()
}

const handleFileSizeChange = (val) => {
  filePagination.pageSize = val
  loadRecordFiles()
}

const handleFileCurrentChange = (val) => {
  filePagination.page = val
  loadRecordFiles()
}

onMounted(() => {
  loadRecordPlans()
  loadRecordFiles()
})
</script>

<style scoped>
.record-container {
  padding: 20px;
}

.card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
}
</style>
