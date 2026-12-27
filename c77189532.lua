--ヴァレット・コーダー
--not fully implemented
-- 效果：
-- 这个卡名的①③的效果1回合各能使用1次。
-- ①：把自己场上的电子界族怪兽作为「码语者」怪兽的连接素材的场合，手卡的这张卡也能作为连接素材。
-- ②：把这张卡在「枪管」怪兽的连接召唤使用的场合，可以把这张卡的种族当作龙族使用。
-- ③：把自己场上的这张卡作为「枪管」怪兽的连接素材的场合，手卡的暗属性怪兽也能有最多1只作为连接素材。
local s,id,o=GetID()
-- 初始化卡片效果：注册①从手卡作为「码语者」连接素材、②在「枪管」连接召唤时视为龙族的标记效果、③作为「枪管」连接素材时允许手卡1只暗属性怪兽作为连接素材的效果。（注：静态分析YGO251报缺少RACE_DRAGON属误报，②效果改用自身卡号id作标记供部分枪管连接怪兽脚本以IsHasEffect(77189532)反向检测；但并非所有枪管怪兽均已适配，故脚本头标有--not fully implemented）
function s.initial_effect(c)
	-- 这个卡名的①③的效果1回合各能使用1次。①：把自己场上的电子界族怪兽作为「码语者」怪兽的连接素材的场合，手卡的这张卡也能作为连接素材。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetCode(EFFECT_EXTRA_LINK_MATERIAL)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetValue(s.matval1)
	c:RegisterEffect(e1)
	-- ②：把这张卡在「枪管」怪兽的连接召唤使用的场合，可以把这张卡的种族当作龙族使用。（通过注册以自身卡号id为Code的标记效果供部分「枪管」连接怪兽以IsHasEffect(77189532)检测实现）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetCode(id)
	e2:SetRange(LOCATION_MZONE)
	c:RegisterEffect(e2)
	-- ③：把自己场上的这张卡作为「枪管」怪兽的连接素材的场合，手卡的暗属性怪兽也能有最多1只作为连接素材。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetCode(EFFECT_EXTRA_LINK_MATERIAL)
	e3:SetRange(LOCATION_MZONE)
	e3:SetTargetRange(LOCATION_HAND,0)
	-- 限定③效果赋予额外连接素材资格的范围为手卡中的暗属性怪兽
	e3:SetTarget(aux.TargetBoolFunction(Card.IsAttribute,ATTRIBUTE_DARK))
	e3:SetCountLimit(1,id+o)
	e3:SetValue(s.matval2)
	c:RegisterEffect(e3)
end
-- 筛选器：判断卡片c是否为自己（tp）怪兽区域的电子界族怪兽
function s.mfilter(c,tp)
	return c:IsLocation(LOCATION_MZONE) and c:IsRace(RACE_CYBERSE) and c:IsControler(tp)
end
-- 筛选器：判断卡片c是否为手卡中的本卡（同名卡弹丸编码员）
function s.exmfilter(c)
	return c:IsLocation(LOCATION_HAND) and c:IsCode(id)
end
-- ①效果的素材校验函数：若目标连接怪兽不是「码语者」(0x101)则返回false；否则在已有素材组mg时要求其中包含自己场上的电子界族怪兽，且不包含另一张手卡的弹丸编码员
function s.matval1(e,lc,mg,c,tp)
	if not lc:IsSetCard(0x101) then return false,nil end
	return true,not mg or mg:IsExists(s.mfilter,1,nil,tp) and not mg:IsExists(s.exmfilter,1,nil)
end
-- 检查手卡中的暗属性怪兽c是否带有除本卡③效果以外、且同样适用于当前连接怪兽lc的额外连接素材效果（用于防止多个手卡额外素材效果同时生效导致数量超出限制）
function s.exmatcheck(c,lc,tp)
	if not c:IsLocation(LOCATION_HAND) then return false end
	local le={c:IsHasEffect(EFFECT_EXTRA_LINK_MATERIAL,tp)}
	for _,te in pairs(le) do
		local f=te:GetValue()
		local related,valid=f(te,lc,nil,c,tp)
		if related and not te:GetHandler():IsCode(id) then return false end
	end
	return true
end
-- ③效果的素材校验函数：若目标连接怪兽不是「枪管」(0x10f)则返回false；否则在已有素材组mg时要求其中包含场上的这张卡，且不包含其他经由③效果从手卡追加的暗属性额外连接素材（最多1只）
function s.matval2(e,lc,mg,c,tp)
	if not lc:IsSetCard(0x10f) then return false,nil end
	return true,not mg or mg:IsContains(e:GetHandler()) and not mg:IsExists(s.exmatcheck,1,nil,lc,tp)
end
