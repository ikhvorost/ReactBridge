/**
 * Renders the native test view and evaluates source strings sent by native code (`JSEvaluator.evaluate`).
 * The native tests in `ios/RNAppTests` use it to call the native modules and check the results.
 *
 * @format
 */

import React, {useEffect, useRef} from 'react';
import {
  findNodeHandle,
  NativeEventEmitter,
  NativeModules,
  requireNativeComponent,
  StyleSheet,
  type NativeSyntheticEvent,
  type ColorValue,
  type ViewProps,
} from 'react-native';

interface ViewEvent {
  value: string;
}

interface EvaluateEvent {
  id: string;
  source: string;
}

const { TestModule, TestEmitter, JSEvaluator } = NativeModules;

/** Values of the events sent by the native test view, by handler name. */
const viewEvents: Record<string, string> = {};

/** Evaluates the sources sent by native code in the global scope, where the test modules are available. */
export function startJSEvaluator(): void {
  Object.assign(globalThis, { NativeModules, TestModule, TestEmitter, NativeEventEmitter, viewEvents });

  const emitter = new NativeEventEmitter(JSEvaluator);
  emitter.addListener('Evaluate', async ({ id, source }: EvaluateEvent) => {
    try {
      // Indirect `eval` runs the source in the global scope.
      // eslint-disable-next-line no-eval
      const result: unknown = await (0, eval)(source);
      JSEvaluator.respond(id, { value: result ?? null });
    } catch (error) {
      JSEvaluator.respond(id, { error: String(error) });
    }
  });
  JSEvaluator.ready();
}

interface TestViewProps extends ViewProps {
  title?: string;
  radius?: number;
  tint?: ColorValue;
  customValue?: string;
  onPress?: (event: NativeSyntheticEvent<ViewEvent>) => void;
  onDirect?: (event: NativeSyntheticEvent<ViewEvent>) => void;
  onCapturing?: (event: NativeSyntheticEvent<ViewEvent>) => void;
}

const NativeTestView = requireNativeComponent<TestViewProps>('TestView');

/** Renders the native test view with every kind of property. */
export function ReactBridgeTestView(): React.JSX.Element {
  const ref = useRef<React.ElementRef<typeof NativeTestView>>(null);

  // Native tests call methods of the view manager with the React tag of the view.
  useEffect(() => {
    Object.assign(globalThis, { testViewTag: () => findNodeHandle(ref.current) });
  }, []);

  return (
    <NativeTestView
      ref={ref}
      style={styles.view}
      title="Hello"
      radius={8}
      tint="red"
      customValue="abc"
      onPress={event => (viewEvents.onPress = event.nativeEvent.value)}
      onDirect={event => (viewEvents.onDirect = event.nativeEvent.value)}
      onCapturing={event => (viewEvents.onCapturing = event.nativeEvent.value)}
    />
  );
}

const styles = StyleSheet.create({
  view: {
    width: 1,
    height: 1,
  },
});
