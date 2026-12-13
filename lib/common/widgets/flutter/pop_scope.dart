// Copyright 2014 The Flutter Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:flutter/widgets.dart' show PopScope;

/// Bind to the nearest ModalRoute, including popup and nested navigators.
/// Flutter owns registration, disposal and NavigationNotification updates.
// ignore: camel_case_types
typedef popScope = PopScope<Object?>;
