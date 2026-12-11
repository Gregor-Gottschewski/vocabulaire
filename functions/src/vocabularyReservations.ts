import {onCall} from "firebase-functions/v2/https";
import {REGION} from "./counters";

/**
 * @deprecated No-op, kept for older app versions. Will be removed in v2.0.
 */
export const reserveVocabularyUpload = onCall(
    {region: REGION, enforceAppCheck: true},
    async (request) => ({reserved: request.data?.count})
);
