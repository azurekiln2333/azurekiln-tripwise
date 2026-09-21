/**
 * 小艺智能体（Agent Framework Kit）接入配置。
 *
 * agentId 在小艺开放平台创建智能体并通过审核后，从配置页链接中获取：
 * 以 "agentproxy" 开头、长度 1~64 的字符串。留空表示未接入。
 *
 * 运行约束：Agent Framework Kit 仅在 HarmonyOS 6.0(API 20)+ 真机上可用
 * （模拟器不支持），并要求设备已登录华为账号、已同意小艺隐私协议、可联网。
 */
export const AGENT_ID: string = '';

/** 未从 Flutter 传入 prompt 时，小艺对话框的首句预设。 */
export const AGENT_DEFAULT_QUERY: string = '帮我规划一次旅行';

export const AGENT_ENTRY_VISIBLE_KEY: string = 'tripwise.agentEntryVisible';
export const AGENT_ENTRY_QUERY_KEY: string = 'tripwise.agentEntryQuery';
