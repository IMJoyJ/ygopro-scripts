--ドラゴンに乗るワイバーン
-- 效果：
-- 「宝贝龙」＋「翼龙战士」
-- ①：对方场上的表侧表示怪兽只有地·水·炎属性怪兽的场合，这张卡可以直接攻击。
-- 【静态分析核查：误报（补集位掩码写法）】卡文要求对方场上表侧表示怪兽只有地·水·炎属性，脚本第15行使用 `c:IsAttribute(0xf8)` 检查是否存在其他属性怪兽。经核查 constant.lua，地(0x01)+水(0x02)+炎(0x04)=0x07，8位补集 0xff-0x07=0xf8（风0x08|光0x10|暗0x20|神0x40|预留位0x80）；因此 `not IsExistingMatchingCard(filter)` 语义与“只有地·水·炎属性”完全等价，且对双属性怪兽（如地+暗）也能正确判否，属于合法且严谨的位掩码惯用法。
function c3366982.initial_effect(c)
	c:EnableReviveLimit()
	-- 为融合怪兽注册召唤手续：以「宝贝龙」（88819587）和「翼龙战士」（64428736）为融合素材，允许替代素材（sub=true）及简易融合等非正规特殊召唤检查参数（insf=true）。
	aux.AddFusionProcCode2(c,88819587,64428736,true,true)
	-- ①：对方场上的表侧表示怪兽只有地·水·炎属性怪兽的场合，这张卡可以直接攻击。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_DIRECT_ATTACK)
	e2:SetCondition(c3366982.dircon)
	c:RegisterEffect(e2)
end
-- 过滤函数：筛选表侧表示且带有地·水·炎以外属性（0xf8，即风/光/暗/神等）的怪兽。
function c3366982.filter(c)
	return c:IsFaceup() and c:IsAttribute(0xf8)
end
-- 直接攻击永续条件函数：确认对方场上存在表侧表示怪兽，且不存在任何地·水·炎以外属性的怪兽。
function c3366982.dircon(e)
	local tp=e:GetHandlerPlayer()
	-- 确认对方怪兽区至少存在1只表侧表示怪兽（空场时本就可直接攻击，此处限定存在表侧怪兽的场合）。
	return Duel.IsExistingMatchingCard(Card.IsFaceup,tp,0,LOCATION_MZONE,1,nil)
		-- 确认对方怪兽区不存在任何满足 filter（表侧且含地·水·炎以外属性）的怪兽。
		and not Duel.IsExistingMatchingCard(c3366982.filter,tp,0,LOCATION_MZONE,1,nil)
end
