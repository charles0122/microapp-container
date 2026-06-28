export interface WxmlAttribute {
  name: string;
  description: string;
  type?: string;
  defaultValue?: string;
  values?: string[];
}

export interface WxmlTag {
  name: string;
  description: string;
  attributes: WxmlAttribute[];
}

export interface WxssProperty {
  name: string;
  description: string;
  values?: string[];
  defaultValue?: string;
}

export interface WxApiParam {
  name: string;
  type: string;
  description: string;
  required?: boolean;
  defaultValue?: string;
  values?: string[];
}

export interface WxApi {
  name: string;
  description: string;
  category: string;
  params?: WxApiParam[];
  returns?: string;
  example?: string;
}
