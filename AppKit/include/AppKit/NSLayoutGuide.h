/*
 This file is part of Darling.

 Copyright (C) 2021 Lubos Dolezel

 Darling is free software: you can redistribute it and/or modify
 it under the terms of the GNU General Public License as published by
 the Free Software Foundation, either version 3 of the License, or
 (at your option) any later version.

 Darling is distributed in the hope that it will be useful,
 but WITHOUT ANY WARRANTY; without even the implied warranty of
 MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 GNU General Public License for more details.

 You should have received a copy of the GNU General Public License
 along with Darling.  If not, see <http://www.gnu.org/licenses/>.
*/

#import <AppKit/AppKitExport.h>
#import <AppKit/AppKitIvarLayout.h>
#import <AppKit/NSLayoutConstraint.h>
#import <Foundation/Foundation.h>
#import <AppKit/NSUserInterfaceItemIdentification.h>

@class NSView, NSLayoutDimension, NSLayoutXAxisAnchor, NSLayoutYAxisAnchor;

@interface NSLayoutGuide : NSObject <NSCoding, NSUserInterfaceItemIdentification>
// The instance variables are AppKit's own. UIKit's classes are built on this one, and iOS
// code that subclasses them must not see them: names such as _frame or _layer would clash
// with its own. The runtime places a subclass's ivars after them either way.
#if !(TARGET_OS_IPHONE && __OBJC2__ && !defined(DARLING_APPKIT_INTERNAL_BUILD))
{
    NSRect _frame;
    NSView *_owningView;
    NSString *_identifier;
    NS_LEGACY_IVAR_PAD(_NSLayoutGuideReserved, 68)
}
#endif

- (instancetype) init;
- (instancetype) initWithCoder: (NSCoder *) coder;
- (void) encodeWithCoder: (NSCoder *) coder;

@property (assign) NSView *owningView;
@property (copy) NSString *identifier;
@property (readonly) NSRect frame;
@property (readonly) BOOL hasAmbiguousLayout API_AVAILABLE(macos(10.11));
- (NSArray *) constraintsAffectingLayoutForOrientation: (NSLayoutConstraintOrientation) orientation API_AVAILABLE(macos(10.11));


@property (readonly, retain) NSLayoutDimension *widthAnchor;
@property (readonly, retain) NSLayoutDimension *heightAnchor;
@property (readonly, retain) NSLayoutXAxisAnchor *leadingAnchor;
@property (readonly, retain) NSLayoutXAxisAnchor *trailingAnchor;
@property (readonly, retain) NSLayoutXAxisAnchor *leftAnchor;
@property (readonly, retain) NSLayoutXAxisAnchor *rightAnchor;
@property (readonly, retain) NSLayoutXAxisAnchor *centerXAnchor;
@property (readonly, retain) NSLayoutYAxisAnchor *topAnchor;
@property (readonly, retain) NSLayoutYAxisAnchor *bottomAnchor;
@property (readonly, retain) NSLayoutYAxisAnchor *centerYAnchor;

@end
