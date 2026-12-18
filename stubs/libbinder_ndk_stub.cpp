// Link-time stub for libbinder_ndk.so (arm32). The real lib is on the device.
// Signatures come from the real headers; the stub bodies are never executed.
#include <android/binder_ibinder.h>
#include <android/binder_manager.h>
#include <android/binder_parcel.h>
#include <android/binder_process.h>
#include <android/binder_status.h>
#include <stdlib.h>

extern "C" {

void ABinderProcess_joinThreadPool(void) {}
bool ABinderProcess_setThreadPoolMaxThreadCount(uint32_t numThreads __unused) { return true; }

bool AIBinder_associateClass(AIBinder* binder __unused, const AIBinder_Class* clazz __unused) {
  return false;
}
AIBinder_Class* AIBinder_Class_define(
    const char* classDescriptor __unused, AIBinder_Class_onCreate onCreate __unused,
    AIBinder_Class_onDestroy onDestroy __unused, AIBinder_Class_onTransact onTransact __unused) {
  return NULL;
}
const char* AIBinder_Class_getDescriptor(const AIBinder_Class* clazz __unused) {
  return NULL;
}
void AIBinder_Class_setOnDump(AIBinder_Class* clazz __unused, AIBinder_onDump onDump __unused) {}
void AIBinder_decStrong(AIBinder* binder __unused) {}
binder_status_t AIBinder_dump(AIBinder* binder __unused, int fd __unused,
                              const char** args __unused, uint32_t numArgs __unused) {
  return 0;
}
const AIBinder_Class* AIBinder_getClass(AIBinder* binder __unused) { return NULL; }
void* AIBinder_getUserData(AIBinder* binder __unused) { return NULL; }
void AIBinder_incStrong(AIBinder* binder __unused) {}
bool AIBinder_isRemote(const AIBinder* binder __unused) { return false; }
AIBinder* AIBinder_new(const AIBinder_Class* clazz __unused, void* userData __unused) { return NULL; }
binder_status_t AIBinder_prepareTransaction(AIBinder* binder __unused, AParcel** in __unused) {
  return 0;
}
binder_status_t AIBinder_transact(AIBinder* binder __unused, transaction_code_t code __unused,
                                  AParcel** in __unused, AParcel** out __unused,
                                  binder_flags_t flags __unused) {
  return 0;
}
void AIBinder_Weak_delete(AIBinder_Weak* weakBinder __unused) {}
AIBinder_Weak* AIBinder_Weak_new(AIBinder* binder __unused) { return NULL; }
AIBinder* AIBinder_Weak_promote(AIBinder_Weak* weakBinder __unused) { return NULL; }

void AParcel_delete(AParcel* parcel __unused) {}
binder_status_t AParcel_readByteArray(const AParcel* parcel __unused, void* arrayData __unused,
                                      AParcel_byteArrayAllocator allocator __unused) {
  return 0;
}
binder_status_t AParcel_readInt32(const AParcel* parcel __unused, int32_t* value __unused) {
  return 0;
}
binder_status_t AParcel_readStatusHeader(const AParcel* parcel __unused, AStatus** status __unused) {
  return 0;
}
binder_status_t AParcel_readStrongBinder(const AParcel* parcel __unused, AIBinder** binder __unused) {
  return 0;
}
binder_status_t AParcel_writeByteArray(AParcel* parcel __unused, const int8_t* arrayData __unused,
                                       int32_t length __unused) {
  return 0;
}
binder_status_t AParcel_writeInt32(AParcel* parcel __unused, int32_t value __unused) { return 0; }
binder_status_t AParcel_writeStatusHeader(AParcel* parcel __unused, const AStatus* status __unused) {
  return 0;
}

binder_exception_t AServiceManager_addService(AIBinder* binder __unused,
                                              const char* instance __unused) {
  return 0;
}

void AStatus_delete(AStatus* status __unused) {}
AStatus* AStatus_fromServiceSpecificError(int32_t serviceSpecific __unused) {
  return NULL;
}
AStatus* AStatus_fromStatus(binder_status_t status __unused) { return NULL; }
bool AStatus_isOk(const AStatus* status __unused) { return true; }
AStatus* AStatus_newOk(void) { return NULL; }

}
