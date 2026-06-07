export type RiskLevel = 'LOW' | 'MODERATE' | 'HIGH' | 'CRITICAL';
export type DataType = 'NUMBER' | 'ENUM' | 'BOOLEAN';

export type TokenResponse = {
  accessToken: string;
  refreshToken: string;
  role: 'USER' | 'ADMIN';
};

export type ParameterDefinition = {
  id: string;
  name: string;
  unit?: string | null;
  dataType: DataType;
};

export type Condition = {
  id: string;
  name: string;
};

export type Profile = {
  profileId: string;
  age: number;
  gender: string;
  heightCm: number;
  weightKg: number;
  dailyWaterGoalMl: number;
  conditions: Condition[];
};

export type Alert = {
  alertId: string;
  ruleId: string;
  severity: 'LOW' | 'MEDIUM' | 'HIGH' | 'CRITICAL';
  message: string;
  status: 'ACTIVE' | 'ACKNOWLEDGED' | 'RESOLVED';
  createdAt: string;
  recommendation?: string | null;
};

export type Article = {
  id: string;
  title: string;
  category: string;
  content: string;
  published: boolean;
  createdAt: string;
  updatedAt: string;
};

export type TrendPoint = {
  createdAt: string;
  riskScore: number;
  riskLevel: RiskLevel;
  waterIntakeMl: number;
  painLevel: number;
  temperature: number;
};

export type Dashboard = {
  currentRiskScore: number;
  currentRiskLevel: RiskLevel;
  waterGoalProgress: {
    currentMl: number;
    goalMl: number;
    percent: number;
  };
  activeAlerts: Alert[];
  sevenDayTrends: TrendPoint[];
  thirtyDayTrends: TrendPoint[];
  recentEducationalArticles: Article[];
};

export type HistorySession = {
  sessionId: string;
  createdAt: string;
  riskScore: number;
  riskLevel: RiskLevel;
  parameters: Array<{ name: string; value: string }>;
};
