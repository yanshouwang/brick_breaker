import 'package:flame/components.dart';

extension ComponentX on Component {
  void removeAllComponents<T extends Component>() {
    final components = children.query<T>();
    removeAll(components);
  }
}
