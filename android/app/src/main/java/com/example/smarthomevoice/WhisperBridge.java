package com.example.yourapp;

public class WhisperBridge {
    static {
        System.loadLibrary("whisper"); // loads libwhisper.so
    }

    // Test method we will implement in C++
    public static native String getVersion();
}
