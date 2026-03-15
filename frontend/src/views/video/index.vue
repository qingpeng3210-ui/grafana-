<template>
  <div class="video-container">
    <el-row :gutter="20">
      <el-col :span="16">
        <el-card class="video-card">
          <template #header>
            <div class="card-header">
              <span>视频预览</span>
              <el-select v-model="selectedChannel" placeholder="选择通道" style="width: 200px;">
                <el-option
                  v-for="channel in channels"
                  :key="channel.channel_id"
                  :label="channel.channel_name"
                  :value="channel.channel_id"
                />
              </el-select>
            </div>
          </template>
          
          <div class="video-player">
            <div v-if="!videoUrl" class="placeholder">
              <el-icon><VideoCamera /></el-icon>
              <p>选择通道开始预览</p>
            </div>
            <video
              v-else
              ref="videoRef"
              :src="videoUrl"
              autoplay
              muted
              class="video-element"
            />
          </div>
        </el-card>
      </el-col>
      
      <el-col :span="8">
        <el-card class="control-card">
          <template #header>
            <span>云台控制</span>
          </template>
          
          <div class="ptz-controls">
            <el-button-group>
              <el-button @click="ptzControl('up')">
                <el-icon><Top /></el-icon>
              </el-button>
              <el-button @click="ptzControl('down')">
                <el-icon><Bottom /></el-icon>
              </el-button>
              <el-button @click="ptzControl('left')">
                <el-icon><Left /></el-icon>
              </el-button>
              <el-button @click="ptzControl('right')">
                <el-icon><Right /></el-icon>
              </el-button>
            </el-button-group>
          </div>
          
          <div class="zoom-controls">
            <el-button @click="ptzControl('zoomIn')">
              <el-icon><ZoomIn /></el-icon>
              放大
            </el-button>
            <el-button @click="ptzControl('zoomOut')">
              <el-icon><ZoomOut /></el-icon>
              缩小
            </el-button>
          </div>
        </el-card>
        
        <el-card class="info-card" style="margin-top: 20px;">
          <template #header>
            <span>通道信息</span>
          </template>
          
          <div class="channel-info">
            <div class="info-item">
              <span class="label">通道ID:</span>
              <span class="value">{{ selectedChannel || '-' }}</span>
            </div>
            <div class="info-item">
              <span class="label">通道名称:</span>
              <span class="value">{{ selectedChannelName || '-' }}</span>
            </div>
            <div class="info-item">
              <span class="label">状态:</span>
              <el-tag :type="channelStatus === 1 ? 'success' : 'danger'">
                {{ channelStatus === 1 ? '在线' : '离线' }}
              </el-tag>
            </div>
          </div>
        </el-card>
      </el-col>
    </el-row>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { ElMessage } from 'element-plus'
import { VideoCamera, Top, Bottom, Left, Right, ZoomIn, ZoomOut } from '@element-plus/icons-vue'
import { getGBChannels } from '@/api/device'

const selectedChannel = ref('')
const channels = ref([])
const videoRef = ref(null)
const videoUrl = ref('')

const selectedChannelName = computed(() => {
  const channel = channels.value.find(c => c.channel_id === selectedChannel.value)
  return channel ? channel.channel_name : ''
})

const channelStatus = computed(() => {
  const channel = channels.value.find(c => c.channel_id === selectedChannel.value)
  return channel ? channel.status : 0
})

const loadChannels = async () => {
  try {
    const res = await getGBChannels()
    channels.value = res.data
  } catch (error) {
    console.error('加载通道列表失败:', error)
  }
}

const ptzControl = (action) => {
  if (!selectedChannel.value) {
    ElMessage.warning('请先选择通道')
    return
  }

  ElMessage.success(`云台控制: ${action}`)
}

const startPreview = () => {
  if (!selectedChannel.value) {
    ElMessage.warning('请先选择通道')
    return
  }

  videoUrl.value = `rtsp://localhost:8554/${selectedChannel.value}`
  ElMessage.success('开始预览')
}

onMounted(() => {
  loadChannels()
})
</script>

<style scoped>
.video-container {
  padding: 20px;
}

.video-card {
  height: 600px;
}

.card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.video-player {
  width: 100%;
  height: 520px;
  background: #000;
  display: flex;
  align-items: center;
  justify-content: center;
}

.placeholder {
  color: #fff;
  text-align: center;
}

.placeholder .el-icon {
  font-size: 64px;
  margin-bottom: 20px;
}

.placeholder p {
  font-size: 18px;
  margin: 0;
}

.video-element {
  width: 100%;
  height: 100%;
  object-fit: contain;
}

.ptz-controls {
  margin-bottom: 20px;
}

.zoom-controls {
  display: flex;
  gap: 10px;
}

.channel-info {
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
</style>
