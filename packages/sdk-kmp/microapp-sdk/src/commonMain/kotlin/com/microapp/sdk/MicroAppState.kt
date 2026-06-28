package com.microapp.sdk

/**
 * State management for MicroApp SDK
 */
class MicroAppState {
    
    enum class State {
        NOT_INITIALIZED,
        INITIALIZING,
        READY,
        LAUNCHING,
        RUNNING,
        SUSPENDED,
        ERROR
    }
    
    private var currentState: State = State.NOT_INITIALIZED
    private var lastError: String? = null
    
    fun getState(): State = currentState
    
    fun setState(state: State) {
        currentState = state
    }
    
    fun getLastError(): String? = lastError
    
    fun setLastError(error: String?) {
        lastError = error
    }
    
    fun isReady(): Boolean = currentState == State.READY
    
    fun isRunning(): Boolean = currentState == State.RUNNING
    
    fun isSuspended(): Boolean = currentState == State.SUSPENDED
    
    override fun toString(): String {
        return "MicroAppState(state=$currentState, lastError=$lastError)"
    }
}
