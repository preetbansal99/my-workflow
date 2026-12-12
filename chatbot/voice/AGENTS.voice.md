# Chatbot Overlay — Real-Time Voice & Phone Bots (`voice`)

> Appended to `core/AGENTS.md` for LiveKit Agents + SIP, Pipecat, Deepgram, and Twilio telephony bots.

## 1. Strict 800ms Voice-to-Voice Latency Budget
Every phone/voice agent MUST instrument and honor the **`< 800ms` median end-to-end voice turnaround budget**:
- **Network / SIP / WebRTC Ingress+Egress:** `~200ms` (deploy media workers in the same region as telephony/LLM POPs)
- **Turn Detection + Streaming STT:** `~400ms` max combined
- **LLM First-Token Latency (TTFT):** `~500ms` max (short streaming system prefix + sentence chunking)
- **Streaming TTS First-Audio Byte:** `~200ms` max

## 2. Turn Detection, Barge-In & Telephony Guardrails
1. **Semantic Turn Detection:** Combine streaming VAD (**`TEN-framework/ten-vad`** or **`snakers4/silero-vad`**) with **`pipecat-ai/smart-turn`** (23 languages including English & Hindi, `10–100ms` CPU inference) so bots do not cut off speakers during natural mid-sentence pauses.
2. **Playback-Receipt Echo Gating:** Gate mic input / VAD thresholds using actual audio playback timestamps (`playback-receipt` tracking), avoiding false self-interruptions on speakerphone/telephony echo.
3. **Instant Barge-In Clearing:** On user speech onset (`input_audio_buffer.speech_started` or equivalent VAD start event), IMMEDIATELY flush outbound audio buffers, cancel active TTS synthesis, and issue **`conversation.item.truncate`** (at actual played audio offset) so conversation history matches only what the caller truly heard.
4. **Telephony & Compliance Basics:**
   - **DTMF Support:** Accept keypad DTMF fallback (`0` for operator, numeric PIN/ZIP/account entry when ASR struggles).
   - **Voicemail / AMD Detection:** Detect answering machines / IVRs cleanly (leave structured message or hang up gracefully instead of conversing with beep prompts).
   - **SIP REFER Human Escalation (`livekit/sip` / Twilio):** Transfer live callers to human queues via **SIP REFER** while simultaneously posting the structured conversation summary + citations to Chatwoot/CRM.
   - Comply with call-recording consent announcements (`"This call may be recorded..."`) before PII collection.

## 3. Voice Simulation & Evals
- Author deterministic LiveKit scenario & evaluation suites (`writing-livekit-scenarios`, `running-livekit-simulations`, `writing-livekit-evals`) covering noisy backgrounds, barge-in interruptions, DTMF fallback, and `< 800ms` latency regression alerts.
