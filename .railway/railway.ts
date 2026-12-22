import { defineRailway, project, service } from "railway/iac";
// This repository manages only its own resources in the environment. Other
// repositories export their own partial name.
// See https://docs.railway.com/infrastructure-as-code#multi-repo-projects
export const partial = "EMSIDrive-API";
export default defineRailway(() => {
  const EMSIDriveAPI = service("EMSIDrive-API", {
    build: { buildEnvironment: "V3", builder: "DOCKERFILE", dockerfilePath: "backend/Dockerfile" },
    healthcheck: "/health",
    healthcheckTimeout: 300,
    replicas: { "ams": 1 },
    networking: { privateNetworkEndpoint: "emsidrive-api" },
  });

  return project("EMSIDrive-Cloud", {
    variables: { managed: false },
    resources: [EMSIDriveAPI],
  });
});
