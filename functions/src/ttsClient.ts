import {GoogleAuth} from "google-auth-library";
import ffmpegPath from "@ffmpeg-installer/ffmpeg";
import ffmpeg from "fluent-ffmpeg";
import {PassThrough} from "node:stream";

ffmpeg.setFfmpegPath(ffmpegPath.path);

const MODEL = "gemini-3.8-flash-lite-tts";
const LOCATION = "eu";
const API_BASE_URL = "https://aiplatform.eu.rep.googleapis.com/v1";

const auth = new GoogleAuth({scopes: "https://www.googleapis.com/auth/cloud-platform"});

export interface SynthesisResult {
    audioContent: Buffer;
    mimeType: string;
}

interface GenerateContentResponse {
    candidates?: {
        content?: {parts?: {inlineData?: {data?: string}}[]};
        finishReason?: string;
    }[];
}

export async function synthesize(text: string, languageCode: string): Promise<SynthesisResult> {
    const wavBuffer = await generateSpeech(text, languageCode);
    const audioContent = await transcodeWavToAacM4a(wavBuffer);

    return {audioContent, mimeType: "audio/mp4"};
}

/**
 * Calls Gemini TTS and returns the audio as WAV.
 */
async function generateSpeech(text: string, languageCode: string): Promise<Buffer> {
    const projectId = await auth.getProjectId();
    const url = `${API_BASE_URL}/projects/${projectId}/locations/${LOCATION}` +
        `/publishers/google/models/${MODEL}:generateContent`;

    const {data} = await auth.request<GenerateContentResponse>({
        url,
        method: "POST",
        data: {
            contents: [{
                role: "user",
                parts: [{
                    text: text,
                    speechMetadata: {style: "Read aloud in a warm, welcoming tone for a language learner."},
                }],
            }],
            generationConfig: {
                responseModalities: ["AUDIO"],
                responseFormat: [{audio: {mimeType: "AUDIO_WAV"}}],
                speechConfig: {
                    languageCode: languageCode,
                    voiceConfig: {voice: "Leda"},
                },
            },
        },
    });

    const candidate = data.candidates?.[0];
    const base64Audio = candidate?.content?.parts?.[0]?.inlineData?.data;
    if (!base64Audio) {
        throw new Error(`Gemini TTS returned no audio (finishReason: ${candidate?.finishReason ?? "none"}).`);
    }

    return Buffer.from(base64Audio, "base64");
}

/**
 * Transcodes WAV/PCM to AAC-LC in an MP4 (.m4a) container, matching the
 */
function transcodeWavToAacM4a(wavBuffer: Buffer): Promise<Buffer> {
    return new Promise((resolve, reject) => {
        const input = new PassThrough();
        input.end(wavBuffer);

        const chunks: Buffer[] = [];
        const output = new PassThrough();
        output.on("data", (chunk) => chunks.push(chunk));
        output.on("end", () => resolve(Buffer.concat(chunks)));
        output.on("error", reject);

        ffmpeg(input)
            .audioCodec("aac")
            .audioBitrate("64k")
            .audioChannels(1)
            .audioFrequency(24000)
            .format("mp4")
            .outputOptions(["-movflags", "frag_keyframe+empty_moov"])
            .on("error", reject)
            .pipe(output, {end: true});
    });
}
