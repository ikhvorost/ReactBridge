/**
 * @format
 */

import { AppRegistry } from 'react-native';
import { ReactBridgeTestView, startJSEvaluator } from './ReactBridgeTests';

AppRegistry.registerComponent('RNApp', () => ReactBridgeTestView);

startJSEvaluator();
