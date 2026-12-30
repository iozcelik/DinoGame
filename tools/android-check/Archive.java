package com.iozcelik.dinodunyasi.kontrol;

import java.io.IOException;
import java.io.InputStream;
import java.io.InterruptedIOException;
import java.io.OutputStream;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;

/** The archived GitHub release is the reference, not the file name or the rounded size. */
final class Archive {
    static final String PACKAGE = "com.iozcelik.dinodunyasi.kesif";
    static final long LENGTH = 63_604_566L;
    static final String SHA = "b374571c6198208ce3ba62be43391d659df78ba5d1cd153ba04965beb74abf6e";
    static final String SIGNER = "432ab88d2d683f39bc44159144d4b32e12a14809366fc5e66b649577e4f89426";
    enum Result { SAME, SHORT, LONG, DIFFERENT }

    private static MessageDigest sha256() {
        try {
            return MessageDigest.getInstance("SHA-256");
        } catch (NoSuchAlgorithmException e) {
            throw new AssertionError(e);
        }
    }

    private static String hex(byte[] data) {
        StringBuilder result = new StringBuilder();
        for (byte b : data) {
            result.append(Character.forDigit((b >> 4) & 15, 16));
            result.append(Character.forDigit(b & 15, 16));
        }
        return result.toString();
    }

    static boolean sameSigner(byte[] certificate) {
        return SIGNER.equals(hex(sha256().digest(certificate)));
    }

    // Document providers can report an unknown length. Bound the copy independently.
    static Result copyAndCheck(InputStream input, OutputStream out) throws IOException {
        byte[] buffer = new byte[65536];
        long length = 0;
        MessageDigest digest = sha256();
        for (int n; (n = input.read(buffer)) != -1; ) {
            if (Thread.currentThread().isInterrupted()) throw new InterruptedIOException();
            length += n;
            if (length > LENGTH) return Result.LONG;
            digest.update(buffer, 0, n);
            out.write(buffer, 0, n);
        }
        if (length < LENGTH) return Result.SHORT;
        return SHA.equals(hex(digest.digest())) ? Result.SAME : Result.DIFFERENT;
    }
}
