/**
 * HomeScreen - 首页
 */

import React from 'react';
import {
  View,
  Text,
  TouchableOpacity,
  StyleSheet,
  ScrollView,
} from 'react-native';

function HomeScreen({ navigation }: any): React.JSX.Element {
  const handleOpenTodo = () => {
    navigation.navigate('TodoApplet');
  };

  const handleOpenWeather = () => {
    // 模拟打开天气小程序
    navigation.navigate('Store');
  };

  const quickApplets = [
    { id: 'todo', name: '待办清单', icon: '📝', onPress: handleOpenTodo },
    { id: 'weather', name: '天气预报', icon: '🌤️', onPress: handleOpenWeather },
    { id: 'calculator', name: '计算器', icon: '🧮', onPress: handleOpenWeather },
    { id: 'timer', name: '倒计时', icon: '⏱️', onPress: handleOpenWeather },
  ];

  return (
    <ScrollView style={styles.container} showsVerticalScrollIndicator={false}>
      {/* 欢迎卡片 */}
      <View style={styles.welcomeCard}>
        <Text style={styles.welcomeTitle}>欢迎使用 MicroApp</Text>
        <Text style={styles.welcomeSubtitle}>
          轻松集成小程序能力，构建丰富的移动应用
        </Text>
      </View>

      {/* 快捷入口 */}
      <View style={styles.section}>
        <Text style={styles.sectionTitle}>快捷入口</Text>
        <View style={styles.quickGrid}>
          {quickApplets.map((applet) => (
            <TouchableOpacity
              key={applet.id}
              style={styles.quickItem}
              onPress={applet.onPress}
              activeOpacity={0.7}
            >
              <View style={styles.quickIcon}>
                <Text style={styles.quickIconText}>{applet.icon}</Text>
              </View>
              <Text style={styles.quickName}>{applet.name}</Text>
            </TouchableOpacity>
          ))}
        </View>
      </View>

      {/* 功能特点 */}
      <View style={styles.section}>
        <Text style={styles.sectionTitle}>功能特点</Text>
        <View style={styles.featureList}>
          <View style={styles.featureItem}>
            <Text style={styles.featureIcon}>🚀</Text>
            <View style={styles.featureContent}>
              <Text style={styles.featureTitle}>高性能</Text>
              <Text style={styles.featureDesc}>原生渲染，流畅体验</Text>
            </View>
          </View>
          <View style={styles.featureItem}>
            <Text style={styles.featureIcon}>🔒</Text>
            <View style={styles.featureContent}>
              <Text style={styles.featureTitle}>安全可靠</Text>
              <Text style={styles.featureDesc}>沙箱隔离，安全可控</Text>
            </View>
          </View>
          <View style={styles.featureItem}>
            <Text style={styles.featureIcon}>📱</Text>
            <View style={styles.featureContent}>
              <Text style={styles.featureTitle}>跨平台</Text>
              <Text style={styles.featureDesc}>iOS/Android 一套代码</Text>
            </View>
          </View>
          <View style={styles.featureItem}>
            <Text style={styles.featureIcon}>🔌</Text>
            <View style={styles.featureContent}>
              <Text style={styles.featureTitle}>易集成</Text>
              <Text style={styles.featureDesc}>简单 API，快速上手</Text>
            </View>
          </View>
        </View>
      </View>

      {/* 版本信息 */}
      <View style={styles.versionInfo}>
        <Text style={styles.versionText}>MicroApp SDK v1.0.0</Text>
      </View>
    </ScrollView>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: '#f5f5f5',
  },
  welcomeCard: {
    margin: 16,
    padding: 20,
    backgroundColor: '#1890ff',
    borderRadius: 12,
  },
  welcomeTitle: {
    fontSize: 22,
    fontWeight: '700',
    color: '#fff',
    marginBottom: 8,
  },
  welcomeSubtitle: {
    fontSize: 14,
    color: 'rgba(255, 255, 255, 0.8)',
    lineHeight: 20,
  },
  section: {
    marginHorizontal: 16,
    marginBottom: 20,
  },
  sectionTitle: {
    fontSize: 17,
    fontWeight: '600',
    color: '#333',
    marginBottom: 12,
  },
  quickGrid: {
    flexDirection: 'row',
    flexWrap: 'wrap',
    justifyContent: 'space-between',
  },
  quickItem: {
    width: '48%',
    backgroundColor: '#fff',
    borderRadius: 12,
    padding: 16,
    marginBottom: 12,
    alignItems: 'center',
  },
  quickIcon: {
    width: 56,
    height: 56,
    borderRadius: 28,
    backgroundColor: '#f5f5f5',
    justifyContent: 'center',
    alignItems: 'center',
    marginBottom: 8,
  },
  quickIconText: {
    fontSize: 28,
  },
  quickName: {
    fontSize: 14,
    fontWeight: '500',
    color: '#333',
  },
  featureList: {
    backgroundColor: '#fff',
    borderRadius: 12,
    padding: 4,
  },
  featureItem: {
    flexDirection: 'row',
    alignItems: 'center',
    padding: 16,
  },
  featureIcon: {
    fontSize: 24,
    marginRight: 12,
  },
  featureContent: {
    flex: 1,
  },
  featureTitle: {
    fontSize: 15,
    fontWeight: '600',
    color: '#333',
    marginBottom: 2,
  },
  featureDesc: {
    fontSize: 13,
    color: '#999',
  },
  versionInfo: {
    alignItems: 'center',
    paddingVertical: 20,
  },
  versionText: {
    fontSize: 12,
    color: '#999',
  },
});

export default HomeScreen;
