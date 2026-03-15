<template>
  <div class="phone-container">
    <el-row :gutter="20">
      <el-col :span="12">
        <el-card class="dialer-card">
          <template #header>
            <div class="card-header">
              <span>软电话</span>
              <el-tag :type="callStatus === 'idle' ? 'success' : 'danger'">
                {{ callStatusText }}
              </el-tag>
            </div>
          </template>
          
          <div class="dialer">
            <div class="number-display">
              <input 
                v-model="phoneNumber" 
                type="text" 
                placeholder="请输入号码"
                class="number-input"
                readonly
              />
            </div>
            
            <div class="keypad">
              <div v-for="key in keypad" :key="key.value" 
                   class="key" 
                   @click="pressKey(key.value)">
                {{ key.label }}
              </div>
            </div>
            
            <div class="actions">
              <el-button type="primary" size="large" @click="makeCall" :disabled="!phoneNumber || calling">
                <el-icon><Phone /></el-icon>
                {{ calling ? '通话中' : '拨打' }}
              </el-button>
              <el-button type="danger" size="large" @click="hangupCall" :disabled="!calling">
                <el-icon><PhoneFilled /></el-icon>
                挂断
              </el-button>
            </div>
          </div>
        </el-card>
      </el-col>
      
      <el-col :span="12">
        <el-card class="info-card">
          <template #header>
            <span>通话信息</span>
          </template>
          
          <div class="call-info">
            <div class="info-item">
              <span class="label">当前状态:</span>
              <span class="value">{{ callStatusText }}</span>
            </div>
            <div class="info-item">
              <span class="label">对方号码:</span>
              <span class="value">{{ phoneNumber || '-' }}</span>
            </div>
            <div class="info-item">
              <span class="label">通话时长:</span>
              <span class="value">{{ callDuration }}</span>
            </div>
            <div class="info-item">
              <span class="label">开始时间:</span>
              <span class="value">{{ callStartTime || '-' }}</span>
            </div>
          </div>
        </el-card>
        
        <el-card class="recent-card" style="margin-top: 20px;">
          <template #header>
            <span>最近通话</span>
          </template>
          
          <el-table :data="recentCalls" border style="width: 100%">
            <el-table-column prop="caller_number" label="主叫号码" width="120" />
            <el-table-column prop="callee_number" label="被叫号码" width="120" />
            <el-table-column prop="start_time" label="开始时间" width="180" />
            <el-table-column prop="duration" label="时长(秒)" width="100" />
            <el-table-column prop="status" label="状态" width="100">
              <template #default="{ row }">
                <el-tag :type="row.status === 1 ? 'success' : 'warning'">
                  {{ row.status === 1 ? '已接' : '未接' }}
                </el-tag>
              </template>
            </el-table-column>
          </el-table>
        </el-card>
      </el-col>
    </el-row>
  </div>
</template>

<script setup>
import { ref, reactive, onMounted, onUnmounted } from 'vue'
import { ElMessage } from 'element-plus'
import { Phone, PhoneFilled } from '@element-plus/icons-vue'
import { makeCall as makeCallApi, hangupCall, getCallRecords } from '@/api/call'

const phoneNumber = ref('')
const calling = ref(false)
const callStatus = ref('idle')
const callStartTime = ref('')
const callDuration = ref('00:00:00')

const recentCalls = ref([])

const keypad = [
  { value: '1', label: '1' },
  { value: '2', label: '2' },
  { value: '3', label: '3' },
  { value: '4', label: '4' },
  { value: '5', label: '5' },
  { value: '6', label: '6' },
  { value: '7', label: '7' },
  { value: '8', label: '8' },
  { value: '9', label: '9' },
  { value: '*', label: '*' },
  { value: '0', label: '0' },
  { value: '#', label: '#' }
]

const callStatusText = computed(() => {
  const statusMap = {
    idle: '空闲',
    calling: '呼叫中',
    connected: '已接通',
    ringing: '振铃中'
  }
  return statusMap[callStatus.value] || '空闲'
})

let timer = null
let seconds = 0

const pressKey = (value) => {
  if (phoneNumber.value.length < 20) {
    phoneNumber.value += value
  }
}

const makeCall = async () => {
  if (!phoneNumber.value) {
    ElMessage.warning('请输入号码')
    return
  }

  try {
    const res = await makeCallApi({
      caller_number: '1001',
      callee_number: phoneNumber.value
    })
    
    calling.value = true
    callStatus.value = 'calling'
    callStartTime.value = new Date().toLocaleString()
    ElMessage.success('正在呼叫...')
    
    startTimer()
  } catch (error) {
    ElMessage.error('呼叫失败')
  }
}

const hangupCall = async () => {
  if (!calling.value) return

  try {
    await hangupCall(currentCallId.value)
    
    calling.value = false
    callStatus.value = 'idle'
    stopTimer()
    ElMessage.success('通话已挂断')
    
    loadRecentCalls()
  } catch (error) {
    ElMessage.error('挂断失败')
  }
}

const startTimer = () => {
  seconds = 0
  timer = setInterval(() => {
    seconds++
    const h = Math.floor(seconds / 3600).toString().padStart(2, '0')
    const m = Math.floor((seconds % 3600) / 60).toString().padStart(2, '0')
    const s = (seconds % 60).toString().padStart(2, '0')
    callDuration.value = `${h}:${m}:${s}`
  }, 1000)
}

const stopTimer = () => {
  if (timer) {
    clearInterval(timer)
    timer = null
  }
  callDuration.value = '00:00:00'
}

const loadRecentCalls = async () => {
  try {
    const res = await getCallRecords({ page: 1, page_size: 10 })
    recentCalls.value = res.data.list
  } catch (error) {
    console.error('加载通话记录失败:', error)
  }
}

const currentCallId = ref(null)

onMounted(() => {
  loadRecentCalls()
})

onUnmounted(() => {
  stopTimer()
})
</script>

<style scoped>
.phone-container {
  padding: 20px;
}

.dialer-card {
  height: 600px;
}

.card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.dialer {
  display: flex;
  flex-direction: column;
  gap: 20px;
  padding: 20px;
}

.number-display {
  margin-bottom: 20px;
}

.number-input {
  width: 100%;
  font-size: 24px;
  text-align: center;
  padding: 15px;
  border: 2px solid #dcdfe6;
  border-radius: 8px;
  background: #f5f7fa;
}

.keypad {
  display: grid;
  grid-template-columns: repeat(3, 1fr);
  gap: 10px;
  margin-bottom: 20px;
}

.key {
  padding: 20px;
  font-size: 24px;
  font-weight: bold;
  text-align: center;
  background: #f5f7fa;
  border: 1px solid #dcdfe6;
  border-radius: 8px;
  cursor: pointer;
  transition: all 0.3s;
}

.key:hover {
  background: #e6f7ff;
  transform: scale(1.05);
}

.key:active {
  background: #d9ecff;
  transform: scale(0.95);
}

.actions {
  display: flex;
  gap: 10px;
}

.actions .el-button {
  flex: 1;
}

.call-info {
  display: flex;
  flex-direction: column;
  gap: 15px;
}

.info-item {
  display: flex;
  justify-content: space-between;
  padding: 10px 0;
  border-bottom: 1px solid #f0f0f0;
}

.info-item:last-child {
  border-bottom: none;
}

.info-item .label {
  color: #909399;
  font-weight: 500;
}

.info-item .value {
  color: #303133;
  font-weight: bold;
}

.recent-card {
  margin-top: 20px;
}
</style>
