/**
 * 示例应用入口
 * MicroApp React Native SDK Demo
 */

import React, { useEffect, useState } from 'react';
import {
  View,
  Text,
  StyleSheet,
  ActivityIndicator,
} from 'react-native';
import { NavigationContainer } from '@react-navigation/native';
import { createBottomTabNavigator } from '@react-navigation/bottom-tabs';
import { MicroAppSDK, MicroAppContainer } from '../src';

import HomeScreen from './src/HomeScreen';
import StoreScreen from './src/StoreScreen';
import ProfileScreen from './src/ProfileScreen';
import TodoApplet from './src/TodoApplet';

const Tab = createBottomTabNavigator();

// SDK 初始化
MicroAppSDK.init({
  appId: 'demo_app_id',
  appSecret: 'demo_app_secret',
  serverUrl: 'https://demo.microapp.com',
  debug: true,
});

function App(): React.JSX.Element {
  const [isReady, setIsReady] = useState(false);

  useEffect(() => {
    // 模拟初始化延迟
    setTimeout(() => {
      setIsReady(true);
    }, 500);
  }, []);

  if (!isReady) {
    return (
      <View style={styles.loadingContainer}>
        <ActivityIndicator size="large" color="#1890ff" />
        <Text style={styles.loadingText}>加载中...</Text>
      </View>
    );
  }

  return (
    <NavigationContainer>
      <Tab.Navigator
        screenOptions={{
          tabBarActiveTintColor: '#1890ff',
          tabBarInactiveTintColor: '#999',
          tabBarStyle: {
            height: 60,
            paddingBottom: 8,
            paddingTop: 8,
          },
          tabBarLabelStyle: {
            fontSize: 12,
          },
          headerShown: true,
          headerTitleStyle: {
            fontWeight: '600',
          },
        }}
      >
        <Tab.Screen 
          name="首页" 
          component={HomeScreen}
          options={{
            tabBarIcon: ({ color }) => (
              <Text style={{ fontSize: 20 }}>🏠</Text>
            ),
          }}
        />
        <Tab.Screen 
          name="小程序" 
          component={StoreScreen}
          options={{
            tabBarIcon: ({ color }) => (
              <Text style={{ fontSize: 20 }}>📦</Text>
            ),
          }}
        />
        <Tab.Screen 
          name="我的" 
          component={ProfileScreen}
          options={{
            tabBarIcon: ({ color }) => (
              <Text style={{ fontSize: 20 }}>👤</Text>
            ),
          }}
        />
      </Tab.Navigator>
    </NavigationContainer>
  );
}

const styles = StyleSheet.create({
  loadingContainer: {
    flex: 1,
    justifyContent: 'center',
    alignItems: 'center',
    backgroundColor: '#fff',
  },
  loadingText: {
    marginTop: 12,
    fontSize: 14,
    color: '#666',
  },
});

export default App;
