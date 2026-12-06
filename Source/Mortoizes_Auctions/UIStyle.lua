local A=MortoizesAuctions
local E=ElvUI[1]
local fonts=setmetatable({},{__mode='k'})
A.uiColors={gold={215/255,181/255,109/255},blue={118/255,184/255,231/255}}
function A:ColorText(role,value)
 return (role=='gold' and '|cffd7b56d' or '|cff76b8e7')..tostring(value)..'|r'
end
function A:UIFont(label,size,role)
 if not label then return end
 local old=fonts[label] or {}
 size=size or old.size;role=role or old.role or 'body'
 fonts[label]={size=size,role=role}
 local general=E.db and E.db.general
 local fontSize=size and math.max(8,(general and general.fontSize or 11)+size-11) or nil
 if label.FontTemplate then label:FontTemplate(nil,fontSize) end
 local color=self.uiColors[role] or E.media.textcolor or {.9,.9,.9}
 label:SetTextColor(unpack(color))
end
function A:UIFrame(frame)
 frame.workshopTheme=true;frame:SetTemplate('Default')
end
function A:UISelection(frame,selected)
 local base=E.media.backdropcolor;local accent=self.uiColors.blue
 local f=selected and .24 or 0
 frame:SetBackdropColor(base[1]*(1-f)+accent[1]*f,base[2]*(1-f)+accent[2]*f,base[3]*(1-f)+accent[3]*f,1)
end
function A:RefreshUIFonts()
 for font,style in pairs(fonts) do self:UIFont(font,style.size,style.role) end
end
if E.UpdateFontTemplates and hooksecurefunc then hooksecurefunc(E,'UpdateFontTemplates',function() A:RefreshUIFonts() end) end

