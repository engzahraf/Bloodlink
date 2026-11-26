package com.bloodlink.client;

import com.bloodlink.client.network.NetworkManager;
import com.bloodlink.client.ui.NavigationManager;
import com.bloodlink.client.ui.ThemeManager;
import com.bloodlink.client.utils.SessionManager;

import javax.swing.*;

/**
 * BloodLink Client Application Main Entry Point.
 *
 * Command line options:
 *   --mock          Starts application directly in Offline Mock Mode
 *   --host <ip>     Custom TCP server host (default: 127.0.0.1)
 *   --port <port>   Custom TCP server port (default: 9090)
 */
public class Main {

    public static void main(String[] args) {
        // Parse CLI parameters and configuration
        boolean startInMock = false;
        String host = "127.0.0.1";
        int port = 9090;

        // Check environment variables and system properties first
        String envHost = System.getenv("BLOODLINK_SERVER_HOST");
        if (envHost == null || envHost.trim().isEmpty()) {
            envHost = System.getenv("BLOODLINK_HOST");
        }
        if (envHost == null || envHost.trim().isEmpty()) {
            envHost = System.getProperty("bloodlink.server.host");
        }
        if (envHost != null && !envHost.trim().isEmpty()) {
            host = envHost.trim();
        }

        String envPort = System.getenv("BLOODLINK_SERVER_PORT");
        if (envPort == null || envPort.trim().isEmpty()) {
            envPort = System.getProperty("bloodlink.server.port");
        }
        if (envPort != null && !envPort.trim().isEmpty()) {
            try {
                port = Integer.parseInt(envPort.trim());
            } catch (NumberFormatException ignored) {
            }
        }

        for (int i = 0; i < args.length; i++) {
            String arg = args[i];
            if ("--mock".equalsIgnoreCase(arg)) {
                startInMock = true;
            } else if (("--host".equalsIgnoreCase(arg) || "-h".equalsIgnoreCase(arg) || "-host".equalsIgnoreCase(arg)) && i + 1 < args.length) {
                host = args[++i];
            } else if (("--port".equalsIgnoreCase(arg) || "-p".equalsIgnoreCase(arg) || "-port".equalsIgnoreCase(arg)) && i + 1 < args.length) {
                try {
                    port = Integer.parseInt(args[++i]);
                } catch (NumberFormatException ignored) {
                }
            } else if (!arg.startsWith("-") && i == 0) {
                // Positional argument: e.g. java ... Main 192.168.1.50
                host = arg;
            }
        }

        SessionManager.getInstance().setMockMode(startInMock);
        SessionManager.getInstance().setServerHost(host);
        SessionManager.getInstance().setServerPort(port);

        final boolean finalMock = startInMock;
        final String finalHost = host;
        final int finalPort = port;

        // Safe JVM shutdown hook
        Runtime.getRuntime().addShutdownHook(new Thread(() -> {
            System.out.println("[BloodLink] Shutting down client application safely...");
            NetworkManager.getInstance().disconnect();
        }, "BloodLink-ShutdownHook"));

        // Initialize GUI on Swing Event Dispatch Thread (EDT)
        SwingUtilities.invokeLater(() -> {
            try {
                ThemeManager.initializeLookAndFeel();
                NavigationManager navigationManager = new NavigationManager();
                navigationManager.showLogin();
                System.out.println("[BloodLink] Desktop client UI launched successfully (Target: " + finalHost + ":" + finalPort + ", Mock: " + finalMock + ")");
            } catch (Throwable t) {
                System.err.println("[BloodLink] Fatal error initializing client UI: " + t.getMessage());
                t.printStackTrace();
            }
        });
    }
}
