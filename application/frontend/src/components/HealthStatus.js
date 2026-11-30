import React from 'react';

export default function HealthStatus({ healthData, readinessData, onRefresh }) {
  const isHealthy = healthData?.status === 'ok';
  const isDbReady = readinessData?.database_connected === true;

  return (
    <div className="health-card">
      <div className="health-card-header">
        <div className="health-title">
          <span className="platform-indicator">⚡</span>
          <h4>Platform Health & Readiness</h4>
        </div>
        <button className="refresh-btn" onClick={onRefresh} title="Ping Probes">
          🔄 Ping
        </button>
      </div>

      <div className="health-metrics-grid">
        <div className="metric-box">
          <span className="metric-name">Backend API (Liveness)</span>
          <span className={`metric-badge ${isHealthy ? 'badge-ok' : 'badge-fail'}`}>
            {isHealthy ? 'HEALTHY (200)' : 'UNREACHABLE'}
          </span>
        </div>

        <div className="metric-box">
          <span className="metric-name">PostgreSQL (Readiness)</span>
          <span className={`metric-badge ${isDbReady ? 'badge-ok' : 'badge-warn'}`}>
            {isDbReady ? 'CONNECTED' : 'DISCONNECTED'}
          </span>
        </div>

        <div className="metric-box">
          <span className="metric-name">Active Environment</span>
          <span className="metric-value">
            {healthData?.environment ? healthData.environment.toUpperCase() : 'LOCAL DEV'}
          </span>
        </div>

        <div className="metric-box">
          <span className="metric-name">Service Version</span>
          <span className="metric-value">
            v{healthData?.version || '1.0.0'}
          </span>
        </div>
      </div>
    </div>
  );
}
