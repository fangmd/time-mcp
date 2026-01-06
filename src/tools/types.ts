/**
 * 时间工具相关的类型定义
 */

export interface CurrentTimeResult {
  timestamp: string;
  iso: string;
  unix: number;
}

export interface TimeInZoneParams {
  timezone: string;
}

export interface TimeInZoneResult {
  timestamp: string;
  timezone: string;
  iso: string;
}

