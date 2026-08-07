#include <PCSC/winscard.h>
#include <PCSC/wintypes.h>

#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static void print_error(const char *operation, LONG result) {
    fprintf(stderr, "%s failed: 0x%08X\n", operation, (unsigned int)result);
}
int main(void) {
    SCARDCONTEXT context = 0;
    LONG result = SCardEstablishContext(SCARD_SCOPE_SYSTEM, NULL, NULL, &context);
    if (result != SCARD_S_SUCCESS) {
        print_error("SCardEstablishContext", result);
        return 1;
    }

    DWORD readers_size = 0;
    result = SCardListReaders(context, NULL, NULL, &readers_size);
    if (result != SCARD_S_SUCCESS || readers_size == 0) {
        print_error("SCardListReaders", result);
        SCardReleaseContext(context);
        return 1;
    }

    char *readers = calloc(readers_size, sizeof(char));
    if (readers == NULL) {
        fputs("Could not allocate reader list.\n", stderr);
        SCardReleaseContext(context);
        return 1;
    }

    result = SCardListReaders(context, NULL, readers, &readers_size);
    if (result != SCARD_S_SUCCESS) {
        print_error("SCardListReaders", result);
        free(readers);
        SCardReleaseContext(context);
        return 1;
    }

    const char *scl011_reader = NULL;
    for (const char *reader = readers; *reader != '\0'; reader += strlen(reader) + 1) {
        printf("Reader: %s\n", reader);
        if (strstr(reader, "SCL011") != NULL) {
            scl011_reader = reader;
        }
    }

    if (scl011_reader == NULL) {
        fputs("SCL011 reader not found.\n", stderr);
        free(readers);
        SCardReleaseContext(context);
        return 2;
    }

    SCARD_READERSTATE state = {0};
    state.szReader = scl011_reader;
    state.dwCurrentState = SCARD_STATE_UNAWARE;
    result = SCardGetStatusChange(context, 0, &state, 1);
    if (result != SCARD_S_SUCCESS) {
        print_error("SCardGetStatusChange", result);
        free(readers);
        SCardReleaseContext(context);
        return 1;
    }

    if ((state.dwEventState & SCARD_STATE_PRESENT) == 0) {
        puts("SCL011 detected; no card is currently present.");
        free(readers);
        SCardReleaseContext(context);
        return 0;
    }

    SCARDHANDLE card = 0;
    DWORD protocol = 0;
    result = SCardConnect(context, scl011_reader, SCARD_SHARE_SHARED,
        SCARD_PROTOCOL_T0 | SCARD_PROTOCOL_T1, &card, &protocol);
    if (result != SCARD_S_SUCCESS) {
        print_error("SCardConnect", result);
        free(readers);
        SCardReleaseContext(context);
        return 1;
    }

    unsigned char atr[MAX_ATR_SIZE];
    DWORD atr_size = sizeof(atr);
    DWORD state_value = 0;
    char reader_name[256];
    DWORD reader_name_size = sizeof(reader_name);
    result = SCardStatus(card, reader_name, &reader_name_size, &state_value,
        &protocol, atr, &atr_size);
    if (result == SCARD_S_SUCCESS) {
        printf("Card detected; ATR length: %u bytes\n", (unsigned int)atr_size);
    } else {
        print_error("SCardStatus", result);
    }

    SCardDisconnect(card, SCARD_LEAVE_CARD);
    free(readers);
    SCardReleaseContext(context);
    return result == SCARD_S_SUCCESS ? 0 : 1;
}
