<template>
  <div class="alarm-container">
    <el-row :gutter="20">
      <el-col :span="16">
        <el-card class="stats-card">
          <template #header>
            <span>报警统计</span>
          </template>
          
          <el-row :gutter="20">
            <el-col :span="6">
              <div class="stat-item">
                <div class="stat-value">{{ alarmStats.total_count }}</div>
                <div class="stat-label">总报警数</div>
              </div>
            </el-col>
            <el-col :span="6">
              <div class="stat-item">
                <div class="stat-value handled">{{ alarmStats.handled_count }}</div>
                <div class="stat-label">已处理</div>
              </div>
            </el-col>
            <el-col :span="6">
              <div class="stat-item">
                <div class="stat-value unhandled">{{ alarmStats.unhandled_count }}</div>
                <div class="stat-label">未处理</div>
              </div>
            </el-col>
            <el-col :span="6">
              <div class="stat-item">
                <div class="stat-value today">{{ alarmStats.today_count }}</div>
                <div class="stat-label">今日报警</div>
              </div>
            </el-col>
          </el-row>
        </el-card>
      </el-col>
      
      <el-col :span="8">
        <el-card class="filter-card">
          <template #header>
            <span>筛选条件</span>
          </template>
          
          <el-form :model="filterForm" label-width="80px">
            <el-form-item label="设备ID">
              <el-input v-model="filterForm.device_id" placeholder="请输入设备ID" clearable />
            </el-form-item>
            <el-form-item label="报警类型">
              <el-select v-model="filterForm.alarm_type" placeholder="请选择报警类型" clearable>
                <el-option label="全部" :value="-1" />
                <el-option label="移动侦测" :value="0" />
                <el-option label="遮挡" :value="1" />
                <el-option label="丢失" :value="2" />
                <el-option label="其他" :value="3" />
              </el-select>
            </el-form-item>
            <el-form-item label="报警级别">
              <el-select v-model="filterForm.alarm_level" placeholder="请选择报警级别" clearable>
                <el-option label="全部" :value="-1" />
                <el-option label="低" :value="0" />
                <el-option label="中" :value="1" />
                <el-option label="高" :value="2" />
              </el-select>
            </el-form-item>
            <el-form-item label="处理状态">
              <el-select v-model="filterForm.status" placeholder="请选择处理状态" clearable>
                <el-option label="全部" :value="-1" />
                <el-option label="未处理" :value="0" />
                <el-option label="已处理" :value="1" />
              </el-select>
            </el-form-item>
            <el-form-item>
              <el-button type="primary" @click="loadAlarms">查询</el-button>
              <el-button @click="resetFilter">重置</el-button>
            </el-form-item>
          </el-form>
        </el-card>
      </el-col>
    </el-row>
    
    <el-card class="alarm-list-card" style="margin-top: 20px;">
      <template #header>
        <span>报警列表</span>
      </template>
      
      <el-table :data="alarms" border style="width: 100%">
        <el-table-column prop="id" label="ID" width="80" />
        <el-table-column prop="device_id" label="设备ID" width="120" />
        <el-table-column prop="channel_id" label="通道ID" width="120" />
        <el-table-column prop="alarm_type" label="报警类型" width="100">
          <template #default="{ row }">
            <el-tag :type="getAlarmTypeTag(row.alarm_type)">
              {{ getAlarmTypeText(row.alarm_type) }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="alarm_level" label="报警级别" width="100">
          <template #default="{ row }">
            <el-tag :type="getAlarmLevelTag(row.alarm_level)">
              {{ getAlarmLevelText(row.alarm_level) }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="alarm_time" label="报警时间" width="180" />
        <el-table-column prop="alarm_content" label="报警内容" width="200" />
        <el-table-column prop="status" label="状态" width="80">
          <template #default="{ row }">
            <el-tag :type="row.status === 1 ? 'success' : 'danger'">
              {{ row.status === 1 ? '已处理' : '未处理' }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="handle_time" label="处理时间" width="180" />
        <el-table-column label="操作" width="200" fixed="right">
          <template #default="{ row }">
            <el-button link type="primary" size="small" @click="handleView(row)">
              查看
            </el-button>
            <el-button link type="success" size="small" @click="handleHandle(row)" :disabled="row.status === 1">
              处理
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
    </el-card>

    <el-dialog
      v-model="handleDialogVisible"
      title="处理报警"
      width="500px"
      @close="handleDialogClose"
    >
      <el-form :model="handleForm" :rules="handleRules" ref="handleFormRef" label-width="100px">
        <el-form-item label="处理备注" prop="handle_remark">
          <el-input v-model="handleForm.handle_remark" type="textarea" :rows="4" placeholder="请输入处理备注" />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="handleDialogVisible = false">取消</el-button>
        <el-button type="primary" @click="handleHandleSubmit" :loading="submitting">
          确定
        </el-button>
      </template>
    </el-dialog>

    <el-dialog
      v-model="viewDialogVisible"
      title="报警详情"
      width="600px"
      @close="viewDialogVisible = false"
    >
      <el-descriptions :column="2" border>
        <el-descriptions-item label="设备ID">{{ currentAlarm.device_id }}</el-descriptions-item>
        <el-descriptions-item label="通道ID">{{ currentAlarm.channel_id }}</el-descriptions-item>
        <el-descriptions-item label="报警类型">
          <el-tag :type="getAlarmTypeTag(currentAlarm.alarm_type)">
            {{ getAlarmTypeText(currentAlarm.alarm_type) }}
          </el-tag>
        </el-descriptions-item>
        <el-descriptions-item label="报警级别">
          <el-tag :type="getAlarmLevelTag(currentAlarm.alarm_level)">
            {{ getAlarmLevelText(currentAlarm.alarm_level) }}
          </el-tag>
        </el-descriptions-item>
        <el-descriptions-item label="报警时间">{{ currentAlarm.alarm_time }}</el-descriptions-item>
        <el-descriptions-item label="报警内容">{{ currentAlarm.alarm_content }}</el-descriptions-item>
        <el-descriptions-item label="处理状态">
          <el-tag :type="currentAlarm.status === 1 ? 'success' : 'danger'">
            {{ currentAlarm.status === 1 ? '已处理' : '未处理' }}
          </el-tag>
        </el-descriptions-item>
        <el-descriptions-item label="处理时间">{{ currentAlarm.handle_time || '-' }}</el-descriptions-item>
        <el-descriptions-item label="处理备注" :span="2">{{ currentAlarm.handle_remark || '-' }}</el-descriptions-item>
      </el-descriptions>
    </el-dialog>
  </div>
</template>

<script setup>
import { ref, reactive, onMounted } from 'vue'
import { ElMessage } from 'element-plus'
import { getAlarms, handleAlarm } from '@/api/alarm'

const alarms = ref([])
const alarmStats = ref({
  total_count: 0,
  handled_count: 0,
  unhandled_count: 0,
  today_count: 0
})

const handleDialogVisible = ref(false)
const viewDialogVisible = ref(false)
const handleFormRef = ref(null)
const submitting = ref(false)

const pagination = reactive({
  page: 1,
  pageSize: 10,
  total: 0
})

const filterForm = reactive({
  device_id: '',
  alarm_type: -1,
  alarm_level: -1,
  status: -1
})

const handleForm = reactive({
  id: null,
  handle_remark: ''
})

const handleRules = {
  handle_remark: [
    { required: true, message: '请输入处理备注', trigger: 'blur' }
  ]
}

const currentAlarm = ref({})

const loadAlarms = async () => {
  try {
    const params = {
      page: pagination.page,
      page_size: pagination.pageSize
    }
    
    if (filterForm.device_id) params.device_id = filterForm.device_id
    if (filterForm.alarm_type !== -1) params.alarm_type = filterForm.alarm_type
    if (filterForm.alarm_level !== -1) params.alarm_level = filterForm.alarm_level
    if (filterForm.status !== -1) params.status = filterForm.status

    const res = await getAlarms(params)
    alarms.value = res.data.list
    pagination.total = res.data.total
  } catch (error) {
    console.error('加载报警列表失败:', error)
  }
}

const loadAlarmStats = async () => {
  try {
    const res = await getAlarms({ page: 1, page_size: 1 })
    alarmStats.value = res.data.statistics
  } catch (error) {
    console.error('加载报警统计失败:', error)
  }
}

const resetFilter = () => {
  filterForm.device_id = ''
  filterForm.alarm_type = -1
  filterForm.alarm_level = -1
  filterForm.status = -1
  loadAlarms()
}

const handleView = (row) => {
  currentAlarm.value = row
  viewDialogVisible.value = true
}

const handleHandle = (row) => {
  handleForm.id = row.id
  handleForm.handle_remark = ''
  handleDialogVisible.value = true
}

const handleHandleSubmit = async () => {
  if (!handleFormRef.value) return
  
  await handleFormRef.value.validate(async (valid) => {
    if (valid) {
      submitting.value = true
      try {
        await handleAlarm(handleForm.id, handleForm)
        ElMessage.success('处理成功')
        handleDialogVisible.value = false
        loadAlarms()
        loadAlarmStats()
      } catch (error) {
        ElMessage.error('处理失败')
      } finally {
        submitting.value = false
      }
    }
  })
}

const handleDialogClose = () => {
  handleDialogVisible.value = false
  if (handleFormRef.value) {
    handleFormRef.value.resetFields()
  }
}

const getAlarmTypeText = (type) => {
  const typeMap = {
    0: '移动侦测',
    1: '遮挡',
    2: '丢失',
    3: '其他'
  }
  return typeMap[type] || '未知'
}

const getAlarmTypeTag = (type) => {
  const tagMap = {
    0: 'warning',
    1: 'danger',
    2: 'info',
    3: ''
  }
  return tagMap[type] || ''
}

const getAlarmLevelText = (level) => {
  const levelMap = {
    0: '低',
    1: '中',
    2: '高'
  }
  return levelMap[level] || '未知'
}

const getAlarmLevelTag = (level) => {
  const tagMap = {
    0: 'info',
    1: 'warning',
    2: 'danger'
  }
  return tagMap[level] || ''
}

const handleSizeChange = (val) => {
  pagination.pageSize = val
  loadAlarms()
}

const handleCurrentChange = (val) => {
  pagination.page = val
  loadAlarms()
}

onMounted(() => {
  loadAlarms()
  loadAlarmStats()
})
</script>

<style scoped>
.alarm-container {
  padding: 20px;
}

.stats-card {
  margin-bottom: 20px;
}

.stat-item {
  text-align: center;
  padding: 20px;
}

.stat-value {
  font-size: 32px;
  font-weight: bold;
  margin-bottom: 10px;
}

.stat-value.handled {
  color: #67c23a;
}

.stat-value.unhandled {
  color: #f56c6c;
}

.stat-value.today {
  color: #409eff;
}

.stat-label {
  font-size: 14px;
  color: #909399;
}

.filter-card {
  margin-bottom: 20px;
}

.alarm-list-card {
  min-height: 400px;
}
</style>
