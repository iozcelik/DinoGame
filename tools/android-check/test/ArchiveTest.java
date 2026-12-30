package com.iozcelik.dinodunyasi.kontrol;

import java.io.ByteArrayInputStream;
import java.io.InputStream;
import java.io.InterruptedIOException;
import java.io.OutputStream;
import java.nio.file.Files;
import java.nio.file.Paths;

/** Run on the desktop JVM with the published Dino43.apk, outside the app. */
public final class ArchiveTest {
    private static final OutputStream sink = new OutputStream() {
        @Override public void write(int b) {}
        @Override public void write(byte[] b, int offset, int length) {}
    };

    private static void check(byte[] bytes, int length, Archive.Result expected) throws Exception {
        try (InputStream in = new ByteArrayInputStream(bytes, 0, length)) {
            Archive.Result result = Archive.copyAndCheck(in, sink);
            if (result != expected) throw new AssertionError("Expected " + expected + ", got " + result);
            System.out.println("PASS " + result + " (" + length + " bytes)");
        }
    }

    public static void main(String[] args) throws Exception {
        int size = (int) Archive.LENGTH;
        byte[] bytes = new byte[size + 1];
        try (InputStream in = Files.newInputStream(Paths.get(args[0]))) {
            int total = 0;
            while (total < bytes.length) {
                int n = in.read(bytes, total, bytes.length - total);
                if (n == -1) break;
                total += n;
            }
            if (total != size) throw new AssertionError("Expected the 0.4.3 reference APK");
        }
        check(bytes, size, Archive.Result.SAME);
        check(bytes, 0, Archive.Result.SHORT);
        check(bytes, size - 1, Archive.Result.SHORT);
        check(bytes, size + 1, Archive.Result.LONG);
        bytes[size / 2] ^= 1;
        check(bytes, size, Archive.Result.DIFFERENT);
        Thread.currentThread().interrupt();
        try {
            check(bytes, size, Archive.Result.DIFFERENT);
            throw new AssertionError("Copy did not stop");
        } catch (InterruptedIOException expected) {
            System.out.println("PASS cancelled");
        }
    }
}
