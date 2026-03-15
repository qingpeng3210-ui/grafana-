import request from '@/utils/request'

export function getRecordPlans(params) {
  return request({
    url: '/record/plans',
    method: 'get',
    params
  })
}

export function createRecordPlan(data) {
  return request({
    url: '/record/plan/create',
    method: 'post',
    data
  })
}

export function updateRecordPlan(id, data) {
  return request({
    url: `/record/plan/${id}`,
    method: 'put',
    data
  })
}

export function deleteRecordPlan(id) {
  return request({
    url: `/record/plan/${id}`,
    method: 'delete'
  })
}

export function getRecordFiles(params) {
  return request({
    url: '/record/files',
    method: 'get',
    params
  })
}

export function createRecordFile(data) {
  return request({
    url: '/record/file/create',
    method: 'post',
    data
  })
}

export function deleteRecordFile(id) {
  return request({
    url: `/record/file/${id}`,
    method: 'delete'
  })
}

export function getAlarms(params) {
  return request({
    url: '/alarm/list',
    method: 'get',
    params
  })
}

export function handleAlarm(id, data) {
  return request({
    url: `/alarm/handle/${id}`,
    method: 'post',
    data
  })
}

export function getAlarmStatistics(params) {
  return request({
    url: '/alarm/statistics',
    method: 'get',
    params
  })
}
