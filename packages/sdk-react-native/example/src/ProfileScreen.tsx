/**
 * ProfileScreen - 我的
 */

import React, { useState, useEffect } from 'react';
import {
  View,
  Text,
  TouchableOpacity,
  StyleSheet,
  ScrollView,
  Switch,
  Alert,
} from 'react-native';
import { MicroAppSDK } from '../../src';

function ProfileScreen(): React.JSX.Element {
  const [isDebugMode, setIsDebugMode] = useState(false);
  const [cacheSize, setCacheSize] = useState('0 KB');

  useEffect(() => {
    loadCacheInfo();
  }, []);

  const loadCacheInfo = async () => {
    // 模拟缓存大小
    setCacheSize('2.5 MB');
  };

  const handleClearCache = () => {
    Alert.alert(
      '清除缓存',
      '确定要清除所有缓存吗？',
      [
        { text: '取消', style: 'cancel' },
        {
          text: '确定',
          onPress: async () => {
            try {
              await MicroAppSDK.clearCache();
              setCacheSize('0 KB');
              Alert.alert('成功', '缓存已清除');
            } catch (error) {
              Alert.alert('错误', '清除缓存失败');
            }
          },
        },
      ]
    );
  };

  const handleToggleDebug = (value: boolean) => {
    setIsDebugMode(value);
    // 实际项目中这里可能会重新配置 SDK
  };

  const menuItems = [
    {
      title: '账号信息',
      icon: '👤',
      onPress: () => Alert.alert('提示', '账号信息功能开发中'),
    },
    {
      title: '设置',
      icon: '⚙️',
      onPress: () => Alert.alert('提示', '设置功能开发中'),
    },
    {
      title: '帮助中心',
      icon: '❓',
      onPress: () => Alert.alert('提示', '帮助中心功能开发中'),
    },
    {
      title: '关于我们',
      icon: 'ℹ️',
      onPress: () => Alert.alert('提示', '关于我们功能开发中'),
    },
  ];

  return (
    <ScrollView style={styles.container} showsVerticalScrollIndicator={false}>
      {/* 用户信息卡片 */}
      <View style={styles.profileCard}>
        <View style={styles.avatar}>
          <Text style={styles.avatarText}>👤</Text>
        </View>
        <View style={styles.profileInfo}>
          <Text style={styles.userName}>MicroApp 用户</Text>
          <Text style={styles.userId}>ID: demo_user_001</Text>
        </View>
      </View>

      {/* 调试模式 */}
      <View style={styles.section}>
        <Text style={styles.sectionTitle}>开发者选项</Text>
        <View style={styles.settingItem}>
          <View style={styles.settingLeft}>
            <Text style={styles.settingIcon}>🐛</Text>
            <Text style={styles.settingTitle}>调试模式</Text>
          </View>
          <Switch
            value={isDebugMode}
            onValueChange={handleToggleDebug}
            trackColor={{ false: '#e5e5e5', true: '#1890ff' }}
            thumbColor="#fff"
          />
        </View>
        <View style={styles.settingItem}>
          <View style={styles.settingLeft}>
            <Text style={styles.settingIcon}>💾</Text>
            <Text style={styles.settingTitle}>缓存大小</Text>
          </View>
          <Text style={styles.settingValue}>{cacheSize}</Text>
        </View>
        <TouchableOpacity style={styles.settingItem} onPress={handleClearCache}>
          <View style={styles.settingLeft}>
            <Text style={styles.settingIcon}>🗑️</Text>
            <Text style={styles.settingTitle}>清除缓存</Text>
          </View>
          <Text style={styles.settingArrow}>›</Text>
        </TouchableOpacity>
      </View>

      {/* 菜单列表 */}
      <View style={styles.section}>
        <Text style={styles.sectionTitle}>其他</Text>
        <View style={styles.menuList}>
          {menuItems.map((item, index) => (
            <TouchableOpacity
              key={index}
              style={[
                styles.menuItem,
                index < menuItems.length - 1 && styles.menuItemBorder,
              ]}
              onPress={item.onPress}
              activeOpacity={0.7}
            >
              <Text style={styles.menuIcon}>{item.icon}</Text>
              <Text style={styles.menuTitle}>{item.title}</Text>
              <Text style={styles.menuArrow}>›</Text>
            </TouchableOpacity>
          ))}
        </View>
      </View>

      {/* 版本信息 */}
      <View style={styles.footer}>
        <Text style={styles.footerText}>MicroApp React Native SDK</Text>
        <Text style={styles.footerVersion}>版本 1.0.0</Text>
      </View>
    </ScrollView>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: '#f5f5f5',
  },
  profileCard: {
    flexDirection: 'row',
    alignItems: 'center',
    margin: 16,
    padding: 20,
    backgroundColor: '#fff',
    borderRadius: 12,
  },
  avatar: {
    width: 64,
    height: 64,
    borderRadius: 32,
    backgroundColor: '#f5f5f5',
    justifyContent: 'center',
    alignItems: 'center',
    marginRight: 16,
  },
  avatarText: {
    fontSize: 32,
  },
  profileInfo: {
    flex: 1,
  },
  userName: {
    fontSize: 18,
    fontWeight: '600',
    color: '#333',
    marginBottom: 4,
  },
  userId: {
    fontSize: 13,
    color: '#999',
  },
  section: {
    marginHorizontal: 16,
    marginBottom: 20,
  },
  sectionTitle: {
    fontSize: 14,
    fontWeight: '600',
    color: '#999',
    marginBottom: 8,
    paddingLeft: 4,
  },
  settingItem: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    backgroundColor: '#fff',
    paddingHorizontal: 16,
    paddingVertical: 14,
    borderRadius: 8,
    marginBottom: 2,
  },
  settingLeft: {
    flexDirection: 'row',
    alignItems: 'center',
  },
  settingIcon: {
    fontSize: 18,
    marginRight: 12,
  },
  settingTitle: {
    fontSize: 15,
    color: '#333',
  },
  settingValue: {
    fontSize: 14,
    color: '#999',
  },
  settingArrow: {
    fontSize: 20,
    color: '#ccc',
  },
  menuList: {
    backgroundColor: '#fff',
    borderRadius: 12,
    overflow: 'hidden',
  },
  menuItem: {
    flexDirection: 'row',
    alignItems: 'center',
    paddingHorizontal: 16,
    paddingVertical: 14,
  },
  menuItemBorder: {
    borderBottomWidth: StyleSheet.hairlineWidth,
    borderBottomColor: '#f0f0f0',
  },
  menuIcon: {
    fontSize: 18,
    marginRight: 12,
  },
  menuTitle: {
    flex: 1,
    fontSize: 15,
    color: '#333',
  },
  menuArrow: {
    fontSize: 20,
    color: '#ccc',
  },
  footer: {
    alignItems: 'center',
    paddingVertical: 24,
  },
  footerText: {
    fontSize: 13,
    color: '#999',
    marginBottom: 4,
  },
  footerVersion: {
    fontSize: 12,
    color: '#ccc',
  },
});

export default ProfileScreen;
