// Single source of truth for the audio Storage path shape
export const AUDIO_PATH_PATTERN =
    /^users\/([^/]+)\/groups\/([^/]+)\/boxes\/([^/]+)\/audios\/([^/]+)$/;

// A recording is stored as .m4a (recorded, generated) or .mp3 (downloaded sentences).
export const AUDIO_EXTENSIONS = [".m4a", ".mp3"];

export function audioFileNames(vocabId: string): string[] {
    return AUDIO_EXTENSIONS.map((extension) => `${vocabId}${extension}`);
}

export function audioObjectPaths(uid: string, groupId: string, boxId: string, vocabId: string): string[] {
    return audioFileNames(vocabId).map(
        (name) => `users/${uid}/groups/${groupId}/boxes/${boxId}/audios/${name}`
    );
}

export function boxAudioPrefix(uid: string, groupId: string, boxId: string): string {
    return `users/${uid}/groups/${groupId}/boxes/${boxId}/audios/`;
}

export function groupPrefix(uid: string, groupId: string): string {
    return `users/${uid}/groups/${groupId}/boxes/`;
}

export function userStoragePrefix(uid: string): string {
    return `users/${uid}/`;
}
