import React from 'react';
import { Platform } from 'react-native';
import {
  ArrowLeftRight,
  Banknote,
  Beer,
  Building2,
  Calendar,
  Check,
  ChartColumn,
  ChevronLeft,
  ChevronRight,
  Circle,
  CircleAlert,
  CircleArrowDown,
  CircleArrowUp,
  CircleCheck,
  CirclePlus,
  CircleUser,
  Clock,
  Coffee,
  Download,
  Droplets,
  Ellipsis,
  Eye,
  EyeOff,
  FileText,
  Filter,
  House,
  Info,
  KeyRound,
  Layers,
  LayoutGrid,
  Lock,
  LogOut,
  Menu,
  Minus,
  Monitor,
  Moon,
  Package,
  Pencil,
  Plus,
  Printer,
  Receipt,
  RefreshCw,
  Search,
  Settings,
  Share2,
  MessageCircle,
  Shield,
  ShoppingCart,
  Smartphone,
  Store,
  Sun,
  Tag,
  Trash2,
  TriangleAlert,
  User,
  UserPlus,
  Users,
  Wallet,
  Wine,
  X,
  Zap,
} from 'lucide-react-native';

/**
 * Les écrans utilisent encore les noms d'icônes Ionicons (« cube-outline », « receipt »…).
 * On les traduit ici en icônes Lucide : un seul endroit à changer, même trait partout.
 * Les variantes « -outline » et pleines donnent la même icône ; l'état actif se voit à la
 * couleur et à l'épaisseur du trait.
 */
const MAP = {
  add: Plus,
  'add-circle': CirclePlus,
  'alert-circle': CircleAlert,
  'arrow-down-circle': CircleArrowDown,
  'arrow-up-circle': CircleArrowUp,
  beer: Beer,
  business: Building2,
  cafe: Coffee,
  calendar: Calendar,
  card: Wallet,
  cart: ShoppingCart,
  cash: Banknote,
  'chevron-back': ChevronLeft,
  'chevron-forward': ChevronRight,
  checkmark: Check,
  'checkmark-circle': CircleCheck,
  close: X,
  'create': Pencil,
  cube: Package,
  'document-text': FileText,
  download: Download,
  ellipsis: Ellipsis,
  'ellipsis-horizontal': Ellipsis,
  eye: Eye,
  'eye-off': EyeOff,
  filter: Filter,
  flash: Zap,
  grid: LayoutGrid,
  home: House,
  'information-circle': Info,
  key: KeyRound,
  layers: Layers,
  'lock-closed': Lock,
  'log-out': LogOut,
  menu: Menu,
  moon: Moon,
  people: Users,
  person: User,
  'person-add': UserPlus,
  'person-circle': CircleUser,
  'phone-portrait': Smartphone,
  pricetag: Tag,
  print: Printer,
  receipt: Receipt,
  refresh: RefreshCw,
  remove: Minus,
  search: Search,
  settings: Settings,
  share: Share2,
  chatbubble: MessageCircle,
  shield: Shield,
  'stats-chart': ChartColumn,
  storefront: Store,
  sunny: Sun,
  'swap-horizontal': ArrowLeftRight,
  desktop: Monitor,
  time: Clock,
  trash: Trash2,
  wallet: Wallet,
  warning: TriangleAlert,
  water: Droplets,
  wine: Wine,
};

// Icône décorative : masquée aux lecteurs d'écran (le texte voisin porte le sens).
const HIDDEN =
  Platform.OS === 'web' ? { 'aria-hidden': true } : { accessibilityElementsHidden: true, importantForAccessibility: 'no' };

function resolve(name) {
  if (!name) return Circle;
  const base = String(name).replace(/-(outline|sharp)$/, '');
  return MAP[base] || Circle;
}

/**
 * Icône Lucide. `name` accepte les anciens noms Ionicons.
 * `strokeWidth` : 2 par défaut ; les icônes actives de la navigation passent à 2.4.
 */
export function Icon({ name, size = 20, color, strokeWidth = 2, style, ...rest }) {
  const Cmp = resolve(name);
  const filledLook = name && !/-(outline|sharp)$/.test(name) && /^(grid|layers|receipt|time|business|people|settings|add-circle|home)$/.test(name);
  return (
    <Cmp
      size={size}
      color={color}
      strokeWidth={filledLook ? Math.max(strokeWidth, 2.4) : strokeWidth}
      style={style}
      {...HIDDEN}
      {...rest}
    />
  );
}

// Compatibilité : même usage que <Ionicons name=… size=… color=… />.
export const Ionicons = Icon;
