import request from '@/utils/request'

export function getSipDevices(params) {
  return request({
    url: '/device/sip/list',
    method: 'get',
    params
  })
}

export function createSipDevice(data) {
  return request({
    url: '/device/sip/create',
    method: 'post',
    data
  })
}

export function updateSipDevice(id, data) {
  return request({
    url: `/device/sip/${id}`,
    method: 'put',
    data
  })
}

export function deleteSipDevice(id) {
  return request({
    url: `/device/sip/${id}`,
    method: 'delete'
  })
}

export function getGBDevices(params) {
  return request({
    url: '/device/gb/list',
    method: 'get',
    params
  })
}

export function createGBDevice(data) {
  return request({
    url: '/device/gb/create',
    method: 'post',
    data
  })
}

export function updateGBDevice(id, data) {
  return request({
    url: `/device/gb/${id}`,
    method: 'put',
    data
  })
}

export function deleteGBDevice(id) {
  return request({
    url: `/device/gb/${id}`,
    method: 'delete'
  })
}

export function getGBChannels(params) {
  return request({
    url: '/device/gb/channels',
    method: 'get',
    params
  })
}

export function makeCall(data) {
  return request({
    url: '/call/make',
    method: 'post',
    data
  })
}

export function hangupCall(id) {
  return request({
    url: `/call/hangup/${id}`,
    method: 'post'
  })
}

export function getCallRecords(params) {
  return request({
    url: '/call/records',
    method: 'get',
    params
  })
}

export function createConference(data) {
  return request({
    url: '/call/conference/create',
    method: 'post',
    data
  })
}

export function getConferences(params) {
  return request({
    url: '/call/conferences',
    method: 'get',
    params
  })
}

export function joinConference(data) {
  return request({
    url: '/call/conference/join',
    method: 'post',
    data
  })
}

export function leaveConference(id) {
  return request({
    url: `/call/conference/leave/${id}`,
    method: 'post'
  })
}

export function getConferenceMembers(params) {
  return request({
    url: '/call/conference/members',
    method: 'get',
    params
  })
}
