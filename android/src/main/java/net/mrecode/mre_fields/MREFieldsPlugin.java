package net.mrecode.mre_fields;

import android.app.Activity;
import android.content.ActivityNotFoundException;
import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.content.IntentFilter;
import android.os.Build;
import android.os.Bundle;

import androidx.annotation.NonNull;
import androidx.annotation.Nullable;

import com.google.android.gms.auth.api.phone.SmsRetriever;
import com.google.android.gms.common.api.CommonStatusCodes;
import com.google.android.gms.common.api.Status;

import io.flutter.embedding.engine.plugins.FlutterPlugin;
import io.flutter.embedding.engine.plugins.activity.ActivityAware;
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding;
import io.flutter.plugin.common.MethodCall;
import io.flutter.plugin.common.MethodChannel;
import io.flutter.plugin.common.MethodChannel.MethodCallHandler;
import io.flutter.plugin.common.MethodChannel.Result;
import io.flutter.plugin.common.PluginRegistry;

/**
 * Bridges Google Play Services SMS User Consent API to {@code MREOtpField}.
 *
 * <p>Requires no {@code READ_SMS} permission: Android shows a system bottom sheet
 * asking the user whether to allow reading the single incoming verification SMS.
 */
public final class MREFieldsPlugin
    implements FlutterPlugin,
        MethodCallHandler,
        ActivityAware,
        PluginRegistry.ActivityResultListener {

  private static final String CHANNEL_NAME = "net.mrecode.mre_fields/sms_consent";
  private static final int CONSENT_REQUEST_CODE = 28491;

  private MethodChannel channel;
  @Nullable private Context applicationContext;
  @Nullable private Activity activity;
  @Nullable private ActivityPluginBinding activityBinding;
  @Nullable private Result pendingResult;
  private boolean receiverRegistered = false;

  private final BroadcastReceiver smsReceiver =
      new BroadcastReceiver() {
        @Override
        public void onReceive(Context context, Intent intent) {
          if (intent == null || !SmsRetriever.SMS_RETRIEVED_ACTION.equals(intent.getAction())) {
            return;
          }
          final Bundle extras = intent.getExtras();
          if (extras == null) {
            finishPending(null);
            return;
          }
          final Status status = parcelableExtra(extras, SmsRetriever.EXTRA_STATUS, Status.class);
          if (status == null) {
            finishPending(null);
            return;
          }
          final int code = status.getStatusCode();
          if (code == CommonStatusCodes.SUCCESS) {
            final Intent consentIntent =
                parcelableExtra(extras, SmsRetriever.EXTRA_CONSENT_INTENT, Intent.class);
            final Activity currentActivity = activity;
            if (consentIntent == null || currentActivity == null) {
              finishPending(null);
              return;
            }
            try {
              currentActivity.startActivityForResult(consentIntent, CONSENT_REQUEST_CODE);
            } catch (ActivityNotFoundException error) {
              finishPending(null);
            }
          } else if (code == CommonStatusCodes.TIMEOUT) {
            finishPending(null);
          }
        }
      };

  @SuppressWarnings({"deprecation", "unchecked"})
  @Nullable
  private static <T> T parcelableExtra(
      @NonNull Bundle bundle, @NonNull String key, @NonNull Class<T> clazz) {
    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
      return bundle.getParcelable(key, clazz);
    }
    final Object raw = bundle.getParcelable(key);
    return clazz.isInstance(raw) ? (T) raw : null;
  }

  @Override
  public void onAttachedToEngine(@NonNull FlutterPluginBinding binding) {
    applicationContext = binding.getApplicationContext();
    channel = new MethodChannel(binding.getBinaryMessenger(), CHANNEL_NAME);
    channel.setMethodCallHandler(this);
  }

  @Override
  public void onMethodCall(@NonNull MethodCall call, @NonNull Result result) {
    switch (call.method) {
      case "startSmsUserConsent":
        final String sender = call.argument("senderPhoneNumber");
        startSmsUserConsent(sender, result);
        break;
      case "stopSmsUserConsent":
        finishPending(null);
        result.success(null);
        break;
      default:
        result.notImplemented();
        break;
    }
  }

  private void startSmsUserConsent(@Nullable String senderPhoneNumber, @NonNull Result result) {
    final Activity currentActivity = activity;
    final Context appContext = applicationContext;
    if (currentActivity == null || appContext == null) {
      result.success(null);
      return;
    }
    // Cancel any earlier pending wait cleanly before starting a fresh listener.
    finishPending(null);
    pendingResult = result;
    registerReceiverIfNeeded(appContext);

    SmsRetriever.getClient(currentActivity)
        .startSmsUserConsent(senderPhoneNumber)
        .addOnFailureListener(error -> finishPending(null));
  }

  @SuppressWarnings("UnspecifiedRegisterReceiverFlag")
  private void registerReceiverIfNeeded(@NonNull Context appContext) {
    if (receiverRegistered) {
      return;
    }
    final IntentFilter filter = new IntentFilter(SmsRetriever.SMS_RETRIEVED_ACTION);
    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
      appContext.registerReceiver(
          smsReceiver, filter, SmsRetriever.SEND_PERMISSION, null, Context.RECEIVER_EXPORTED);
    } else {
      appContext.registerReceiver(smsReceiver, filter, SmsRetriever.SEND_PERMISSION, null);
    }
    receiverRegistered = true;
  }

  private void unregisterReceiverIfNeeded() {
    if (!receiverRegistered) {
      return;
    }
    receiverRegistered = false;
    final Context appContext = applicationContext;
    if (appContext != null) {
      try {
        appContext.unregisterReceiver(smsReceiver);
      } catch (IllegalArgumentException ignored) {
        // Already unregistered.
      }
    }
  }

  private void finishPending(@Nullable String message) {
    unregisterReceiverIfNeeded();
    final Result target = pendingResult;
    pendingResult = null;
    if (target != null) {
      target.success(message);
    }
  }

  @Override
  public boolean onActivityResult(int requestCode, int resultCode, @Nullable Intent data) {
    if (requestCode != CONSENT_REQUEST_CODE) {
      return false;
    }
    if (resultCode == Activity.RESULT_OK && data != null) {
      final String message = data.getStringExtra(SmsRetriever.EXTRA_SMS_MESSAGE);
      finishPending(message);
    } else {
      finishPending(null);
    }
    return true;
  }

  @Override
  public void onAttachedToActivity(@NonNull ActivityPluginBinding binding) {
    activity = binding.getActivity();
    activityBinding = binding;
    binding.addActivityResultListener(this);
  }

  @Override
  public void onDetachedFromActivityForConfigChanges() {
    if (activityBinding != null) {
      activityBinding.removeActivityResultListener(this);
      activityBinding = null;
    }
    activity = null;
  }

  @Override
  public void onReattachedToActivityForConfigChanges(@NonNull ActivityPluginBinding binding) {
    activity = binding.getActivity();
    activityBinding = binding;
    binding.addActivityResultListener(this);
  }

  @Override
  public void onDetachedFromActivity() {
    if (activityBinding != null) {
      activityBinding.removeActivityResultListener(this);
      activityBinding = null;
    }
    activity = null;
    finishPending(null);
  }

  @Override
  public void onDetachedFromEngine(@NonNull FlutterPluginBinding binding) {
    finishPending(null);
    if (channel != null) {
      channel.setMethodCallHandler(null);
      channel = null;
    }
    applicationContext = null;
  }
}
