# Menu
`divi/menu`

- Category: `module`
- Divi version: 5.19.1
- Schema version: `adba199f8b8c6edead2f9e779cfc40b94ac9bf6c`

## innerContent

| Path | Label | Preset |
|------|-------|--------|
| `logo.logo.settings` | logo.logo.settings | — |

## Element Map

| Element | Type | Decoration Paths |
|---------|------|-----------------|
| `cartIcon` | `object` | `cartIcon.settings.decoration.font` |
| `cartQuantity` | `object` | `cartQuantity.settings.decoration.font`, `cartQuantity.settings.decoration.font.item`, `cartQuantity.settings.decoration.font.item.color`, `cartQuantity.settings.decoration.font.item.family`, `cartQuantity.settings.decoration.font.item.letterSpacing`, `cartQuantity.settings.decoration.font.item.lineHeight`, `cartQuantity.settings.decoration.font.item.size`, `cartQuantity.settings.decoration.font.item.textAlign` |
| `className` | `string` | — |
| `collapsibleMenu` | `object` | `collapsibleMenu.settings.decoration.background`, `collapsibleMenu.settings.decoration.border`, `collapsibleMenu.settings.decoration.boxShadow`, `collapsibleMenu.settings.decoration.spacing` |
| `collapsibleMenuCloseIcon` | `object` | `collapsibleMenuCloseIcon.settings.decoration.font`, `collapsibleMenuCloseIcon.settings.decoration.icon` |
| `collapsibleMenuOpenIcon` | `object` | `collapsibleMenuOpenIcon.settings.decoration.font`, `collapsibleMenuOpenIcon.settings.decoration.icon` |
| `hamburgerMenuIcon` | `object` | `hamburgerMenuIcon.settings.decoration.font` |
| `lock` | `object` | — |
| `logo` | `object` | `logo.settings.decoration.border`, `logo.settings.decoration.border.item`, `logo.settings.decoration.border.item.radius`, `logo.settings.decoration.border.item.styles`, `logo.settings.decoration.boxShadow`, `logo.settings.decoration.boxShadow.item`, `logo.settings.decoration.boxShadow.item.position`, `logo.settings.decoration.boxShadow.item.style` *(+7 more)* |
| `menu` | `object` | `menu.settings.decoration.font`, `menu.settings.decoration.font.item`, `menu.settings.decoration.font.item.family`, `menu.settings.decoration.font.item.textAlign` |
| `menuContent` | `object` | — |
| `menuDropdown` | `object` | `menuDropdown.settings.decoration.background`, `menuDropdown.settings.decoration.font` |
| `menuMobile` | `object` | `menuMobile.settings.decoration.background`, `menuMobile.settings.decoration.font` |
| `metadata` | `object` | — |
| `module` | `object` | `module.settings.decoration.animation`, `module.settings.decoration.attributes`, `module.settings.decoration.background`, `module.settings.decoration.border`, `module.settings.decoration.boxShadow`, `module.settings.decoration.conditions`, `module.settings.decoration.disabledOn`, `module.settings.decoration.filters` *(+12 more)* |
| `searchIcon` | `object` | `searchIcon.settings.decoration.font` |
| `style` | `object` | — |

### `cartIcon` decoration paths

- `cartIcon.settings.decoration.font`

### `cartQuantity` decoration paths

- `cartQuantity.settings.decoration.font`
- `cartQuantity.settings.decoration.font.item`
- `cartQuantity.settings.decoration.font.item.color`
- `cartQuantity.settings.decoration.font.item.family`
- `cartQuantity.settings.decoration.font.item.letterSpacing`
- `cartQuantity.settings.decoration.font.item.lineHeight`
- `cartQuantity.settings.decoration.font.item.size`
- `cartQuantity.settings.decoration.font.item.textAlign`

### `collapsibleMenu` decoration paths

- `collapsibleMenu.settings.decoration.background`
- `collapsibleMenu.settings.decoration.border`
- `collapsibleMenu.settings.decoration.boxShadow`
- `collapsibleMenu.settings.decoration.spacing`

### `collapsibleMenuCloseIcon` decoration paths

- `collapsibleMenuCloseIcon.settings.decoration.font`
- `collapsibleMenuCloseIcon.settings.decoration.icon`

### `collapsibleMenuOpenIcon` decoration paths

- `collapsibleMenuOpenIcon.settings.decoration.font`
- `collapsibleMenuOpenIcon.settings.decoration.icon`

### `hamburgerMenuIcon` decoration paths

- `hamburgerMenuIcon.settings.decoration.font`

### `logo` decoration paths

- `logo.settings.decoration.border`
- `logo.settings.decoration.border.item`
- `logo.settings.decoration.border.item.radius`
- `logo.settings.decoration.border.item.styles`
- `logo.settings.decoration.boxShadow`
- `logo.settings.decoration.boxShadow.item`
- `logo.settings.decoration.boxShadow.item.position`
- `logo.settings.decoration.boxShadow.item.style`
- `logo.settings.decoration.filters`
- `logo.settings.decoration.filters.item`
- `logo.settings.decoration.filters.item.blendMode`
- `logo.settings.decoration.sizing`
- `logo.settings.decoration.sizing.item`
- `logo.settings.decoration.sizing.item.alignment`
- `logo.settings.decoration.sizing.item.minHeight`

### `menu` decoration paths

- `menu.settings.decoration.font`
- `menu.settings.decoration.font.item`
- `menu.settings.decoration.font.item.family`
- `menu.settings.decoration.font.item.textAlign`

### `menuDropdown` decoration paths

- `menuDropdown.settings.decoration.background`
- `menuDropdown.settings.decoration.font`

### `menuMobile` decoration paths

- `menuMobile.settings.decoration.background`
- `menuMobile.settings.decoration.font`

### `module` decoration paths

- `module.settings.decoration.animation`
- `module.settings.decoration.attributes`
- `module.settings.decoration.background`
- `module.settings.decoration.border`
- `module.settings.decoration.boxShadow`
- `module.settings.decoration.conditions`
- `module.settings.decoration.disabledOn`
- `module.settings.decoration.filters`
- `module.settings.decoration.interactions`
- `module.settings.decoration.layout`
- `module.settings.decoration.order`
- `module.settings.decoration.overflow`
- `module.settings.decoration.position`
- `module.settings.decoration.scroll`
- `module.settings.decoration.sizing`
- `module.settings.decoration.spacing`
- `module.settings.decoration.sticky`
- `module.settings.decoration.transform`
- `module.settings.decoration.transition`
- `module.settings.decoration.zIndex`

### `searchIcon` decoration paths

- `searchIcon.settings.decoration.font`

## CSS Selectors

| Element | Selector |
|---------|----------|
| `module` | `{{selector}}.et_pb_menu` |
| `logo` | `{{selector}} .et_pb_menu__logo-wrap img` |
| `menu` | `{{selector}}.et_pb_menu .et_pb_menu__menu > nav > ul li > a` |
| `menuContent` | `{{selector}} .et_pb_menu__menu` |
| `menuMobile` | `{{selector}} .et_mobile_nav_menu` |
| `cartQuantity` | `{{selector}}.et_pb_menu .et_pb_menu__icon.et_pb_menu__icon__with_count .et_pb_menu__cart-count` |
| `cartIcon` | `{{selector}} .et_pb_menu__icon.et_pb_menu__cart-button` |
| `searchIcon` | `{{selector}} .et_pb_menu__icon.et_pb_menu__search-button` |
| `collapsibleMenu` | `{{selector}}.et_pb_menu--collapsible-mobile .et_mobile_menu li.menu-item-has-children > .mobile-toggle, {{selector}}.et_...` |
| `collapsibleMenuOpenIcon` | `{{selector}}.et_pb_menu--collapsible-mobile .et_mobile_menu .mobile-toggle .et_pb_menu__collapsible-icon:before` |
| `collapsibleMenuCloseIcon` | `{{selector}}.et_pb_menu--collapsible-mobile .et_mobile_menu li.et_pb_collapsible_menu_open > .mobile-toggle .et_pb_menu_...` |
