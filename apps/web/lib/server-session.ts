import { cookies } from "next/headers";

import { dataMode } from "./api";
import {
  DEFAULT_FORMER_IDENTITY_KEY,
  DEFAULT_INTERNAL_IDENTITY_KEY,
  FIXTURE_IDENTITY_COOKIE,
  findIdentityByKey,
  type WorkspaceIdentity,
} from "./identity";

export async function currentWorkspaceIdentity(
  preferredKind: "internal" | "former" = "internal",
): Promise<WorkspaceIdentity> {
  if (dataMode() !== "fixtures") {
    return findIdentityByKey(
      preferredKind === "former" ? DEFAULT_FORMER_IDENTITY_KEY : DEFAULT_INTERNAL_IDENTITY_KEY,
    );
  }

  const cookieStore = await cookies();
  const cookieValue = cookieStore.get(FIXTURE_IDENTITY_COOKIE)?.value;
  const identity = findIdentityByKey(cookieValue);

  if (preferredKind === "former" && identity.principalKind !== "former") {
    return findIdentityByKey(DEFAULT_FORMER_IDENTITY_KEY);
  }

  if (preferredKind === "internal" && identity.principalKind !== "internal") {
    return findIdentityByKey(DEFAULT_INTERNAL_IDENTITY_KEY);
  }

  return identity;
}
