// AudioManager.pde (v1.0.0)
// Pengelola musik latar global yang berkelanjutan sejak game dibuka sampai keluar game.
import javax.sound.sampled.AudioSystem;
import javax.sound.sampled.AudioInputStream;
import javax.sound.sampled.Clip;
import javax.sound.sampled.FloatControl;
import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;

class AudioManager {
  boolean musikAktif = true;
  float volumeMusik = 0.65;
  boolean efekSuaraAktif = true;

  Clip bgmClip = null;
  FloatControl gainControl = null;
  boolean clipSiap = false;
  boolean sedangDiputar = false;
  boolean sudahDiinisialisasi = false;
  float volumeTerpasangTerakhir = -1.0;
  boolean statusAktifTerpasangTerakhir = false;
  int waktuCekAudioTerakhirMs = 0;

  void inisialisasi(PApplet app) {
    if (sudahDiinisialisasi) {
      terapkanPengaturanAudio();
      return;
    }
    sudahDiinisialisasi = true;
    muatPreferensiGlobal();
    siapkanClipAudio(app);
    terapkanPengaturanAudio();
  }

  File getPrefsFile() {
    return new File(dataPath("saves/audio_prefs.json"));
  }

  void muatPreferensiGlobal() {
    File f = getPrefsFile();
    if (!f.exists()) {
      musikAktif = true;
      volumeMusik = 0.65;
      efekSuaraAktif = true;
      return;
    }
    try {
      JSONObject obj = loadJSONObject(f.getAbsolutePath());
      if (obj != null) {
        musikAktif = obj.getBoolean("musikAktif", true);
        volumeMusik = constrain(obj.getFloat("volumeMusik", 0.65), 0.0, 1.0);
        efekSuaraAktif = obj.getBoolean("efekSuaraAktif", true);
      }
    } catch (Exception e) {
      musikAktif = true;
      volumeMusik = 0.65;
      efekSuaraAktif = true;
    }
  }

  void simpanPreferensiGlobal() {
    try {
      File folder = new File(dataPath("saves"));
      if (!folder.exists()) folder.mkdirs();

      JSONObject obj = new JSONObject();
      obj.setString("versi", VERSI_GAME);
      obj.setBoolean("musikAktif", musikAktif);
      obj.setFloat("volumeMusik", volumeMusik);
      obj.setBoolean("efekSuaraAktif", efekSuaraAktif);
      saveJSONObject(obj, getPrefsFile().getAbsolutePath());
    } catch (Exception e) {
    }
  }

  void siapkanClipAudio(PApplet app) {
    clipSiap = false;
    sedangDiputar = false;
    volumeTerpasangTerakhir = -1.0;
    tutupClipAman();

    try {
      File audioFile = new File(dataPath("audio/kebun_ambient.wav"));
      AudioInputStream ais = null;
      if (audioFile.exists()) {
        ais = AudioSystem.getAudioInputStream(audioFile);
      } else {
        byte[] wavBytes = buatWavFallbackBytes();
        ais = AudioSystem.getAudioInputStream(new ByteArrayInputStream(wavBytes));
      }

      if (ais != null) {
        Clip c = AudioSystem.getClip();
        c.open(ais);
        bgmClip = c;
        if (bgmClip.isControlSupported(FloatControl.Type.MASTER_GAIN)) {
          gainControl = (FloatControl) bgmClip.getControl(FloatControl.Type.MASTER_GAIN);
        } else if (bgmClip.isControlSupported(FloatControl.Type.VOLUME)) {
          gainControl = (FloatControl) bgmClip.getControl(FloatControl.Type.VOLUME);
        } else {
          gainControl = null;
        }
        clipSiap = true;
      }
    } catch (Throwable t) {
      clipSiap = false;
      bgmClip = null;
      gainControl = null;
    }
  }

  byte[] buatWavFallbackBytes() {
    int sampleRate = 22050;
    float duration = 4.0;
    int numSamples = int(sampleRate * duration);
    float[] notes = {261.63, 329.63, 392.00, 523.25};
    ByteArrayOutputStream pcm = new ByteArrayOutputStream(numSamples * 2);

    for (int n = 0; n < numSamples; n++) {
      float t = n / float(sampleRate);
      int idx = int(t) % notes.length;
      float localT = t - int(t);
      float env = exp(-3.0 * localT) * min(1.0, localT / 0.03);
      float val = 0.22 * env * sin(TWO_PI * notes[idx] * t);
      short s = (short) constrain(val * 32767.0, -32767.0, 32767.0);
      pcm.write(s & 0xff);
      pcm.write((s >> 8) & 0xff);
    }

    byte[] data = pcm.toByteArray();
    int byteRate = sampleRate * 2;
    ByteArrayOutputStream out = new ByteArrayOutputStream(44 + data.length);
    writeAscii(out, "RIFF");
    writeIntLE(out, 36 + data.length);
    writeAscii(out, "WAVE");
    writeAscii(out, "fmt ");
    writeIntLE(out, 16);
    writeShortLE(out, (short) 1);
    writeShortLE(out, (short) 1);
    writeIntLE(out, sampleRate);
    writeIntLE(out, byteRate);
    writeShortLE(out, (short) 2);
    writeShortLE(out, (short) 16);
    writeAscii(out, "data");
    writeIntLE(out, data.length);
    out.write(data, 0, data.length);
    return out.toByteArray();
  }

  void writeAscii(ByteArrayOutputStream out, String s) {
    for (int i = 0; i < s.length(); i++) out.write(s.charAt(i));
  }

  void writeIntLE(ByteArrayOutputStream out, int v) {
    out.write(v & 0xff);
    out.write((v >> 8) & 0xff);
    out.write((v >> 16) & 0xff);
    out.write((v >> 24) & 0xff);
  }

  void writeShortLE(ByteArrayOutputStream out, short v) {
    out.write(v & 0xff);
    out.write((v >> 8) & 0xff);
  }

  void terapkanVolumeKeClip() {
    if (!clipSiap || bgmClip == null || gainControl == null) return;
    float volEfektif = musikAktif ? constrain(volumeMusik, 0.0, 1.0) : 0.0;
    if (abs(volEfektif - volumeTerpasangTerakhir) < 0.0005 && musikAktif == statusAktifTerpasangTerakhir) {
      return;
    }
    try {
      if (gainControl.getType() == FloatControl.Type.MASTER_GAIN) {
        if (volEfektif <= 0.0001) {
          gainControl.setValue(gainControl.getMinimum());
        } else {
          float dB = (float) (20.0 * Math.log10(volEfektif));
          dB = constrain(dB, gainControl.getMinimum(), gainControl.getMaximum());
          gainControl.setValue(dB);
        }
      } else {
        float val = lerp(gainControl.getMinimum(), gainControl.getMaximum(), volEfektif);
        gainControl.setValue(val);
      }
      volumeTerpasangTerakhir = volEfektif;
      statusAktifTerpasangTerakhir = musikAktif;
    } catch (Throwable t) {
    }
  }

  void setMusikAktif(boolean aktif) {
    musikAktif = aktif;
    volumeTerpasangTerakhir = -1.0;
    terapkanPengaturanAudio();
    simpanPreferensiGlobal();
  }

  void setVolumeMusik(float vol) {
    volumeMusik = constrain(vol, 0.0, 1.0);
    if (volumeMusik > 0.0 && !musikAktif) {
      musikAktif = true;
    }
    volumeTerpasangTerakhir = -1.0;
    terapkanPengaturanAudio();
    simpanPreferensiGlobal();
  }

  void setEfekSuaraAktif(boolean aktif) {
    efekSuaraAktif = aktif;
    simpanPreferensiGlobal();
  }

  void terapkanPengaturanAudio() {
    if (!clipSiap || bgmClip == null) return;
    try {
      terapkanVolumeKeClip();
      boolean harusJalan = musikAktif && (volumeMusik > 0.0001);
      if (harusJalan) {
        if (!bgmClip.isRunning()) {
          bgmClip.loop(Clip.LOOP_CONTINUOUSLY);
        }
        sedangDiputar = true;
      } else {
        if (bgmClip.isRunning()) {
          bgmClip.stop();
        }
        sedangDiputar = false;
      }
    } catch (Throwable t) {
      clipSiap = false;
    }
  }

  void update() {
    if (!clipSiap || bgmClip == null) return;
    boolean harusJalan = musikAktif && (volumeMusik > 0.0001);
    if (!harusJalan) return;

    int now = millis();
    if (now - waktuCekAudioTerakhirMs < 350) return;
    waktuCekAudioTerakhirMs = now;

    try {
      terapkanVolumeKeClip();
      if (!bgmClip.isRunning()) {
        bgmClip.loop(Clip.LOOP_CONTINUOUSLY);
      }
      sedangDiputar = bgmClip.isRunning();
    } catch (Throwable t) {
    }
  }

  void hentikanSaatKeluarGame() {
    sedangDiputar = false;
    tutupClipAman();
  }

  void tutupClipAman() {
    if (bgmClip != null) {
      try {
        if (bgmClip.isRunning()) bgmClip.stop();
        bgmClip.close();
      } catch (Throwable t) {
      }
      bgmClip = null;
      gainControl = null;
    }
  }

  String getStatusRingkas() {
    if (!musikAktif || volumeMusik <= 0.0001) {
      return "Musik Latar: Mati (" + int(volumeMusik * 100) + "%)";
    }
    return "Musik Latar Kebun: Menyala (" + int(volumeMusik * 100) + "%)";
  }
}
