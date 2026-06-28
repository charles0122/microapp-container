/**
 * StoreScreen - 小程序商店
 */

import React, { useState, useCallback } from 'react';
import {
  View,
  Text,
  TouchableOpacity,
  StyleSheet,
  Modal,
} from 'react-native';
import { AppletStore, MicroAppContainer, MicroAppSDK } from '../../src';
import { AppletInfo } from '../../src/types/applet';
import TodoApplet from './TodoApplet';

function StoreScreen({ navigation }: any): React.JSX.Element {
  const [showApplet, setShowApplet] = useState(false);
  const [selectedApplet, setSelectedApplet] = useState<AppletInfo | null>(null);
  const [showTodoApplet, setShowTodoApplet] = useState(false);

  const handleAppletSelect = useCallback((applet: AppletInfo) => {
    setSelectedApplet(applet);
    
    // 如果是待办清单小程序，使用内置组件
    if (applet.id === 'todo_app') {
      setShowTodoApplet(true);
    } else {
      setShowApplet(true);
    }
  }, []);

  const handleCloseApplet = useCallback(() => {
    setShowApplet(false);
    setSelectedApplet(null);
  }, []);

  const handleCloseTodoApplet = useCallback(() => {
    setShowTodoApplet(false);
    setSelectedApplet(null);
  }, []);

  return (
    <View style={styles.container}>
      <AppletStore
        onAppletSelect={handleAppletSelect}
        showSearch={true}
        showCategories={true}
      />

      {/* 小程序容器 Modal */}
      <Modal
        visible={showApplet}
        animationType="slide"
        presentationStyle="pageSheet"
        onRequestClose={handleCloseApplet}
      >
        {selectedApplet && (
          <MicroAppContainer
            appletId={selectedApplet.id}
            onClose={handleCloseApplet}
          />
        )}
      </Modal>

      {/* 待办清单小程序 Modal */}
      <Modal
        visible={showTodoApplet}
        animationType="slide"
        presentationStyle="pageSheet"
        onRequestClose={handleCloseTodoApplet}
      >
        <View style={styles.todoModalHeader}>
          <TouchableOpacity onPress={handleCloseTodoApplet} style={styles.closeButton}>
            <Text style={styles.closeButtonText}>关闭</Text>
          </TouchableOpacity>
          <Text style={styles.modalTitle}>待办清单</Text>
          <View style={styles.placeholder} />
        </View>
        <TodoApplet />
      </Modal>
    </View>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: '#f5f5f5',
  },
  todoModalHeader: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    paddingHorizontal: 16,
    paddingVertical: 12,
    backgroundColor: '#fff',
    borderBottomWidth: StyleSheet.hairlineWidth,
    borderBottomColor: '#e5e5e5',
  },
  closeButton: {
    padding: 4,
  },
  closeButtonText: {
    fontSize: 16,
    color: '#1890ff',
  },
  modalTitle: {
    fontSize: 17,
    fontWeight: '600',
    color: '#333',
  },
  placeholder: {
    width: 50,
  },
});

export default StoreScreen;
