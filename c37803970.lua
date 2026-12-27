--アメイジング・ペンデュラム
-- 效果：
-- 「惊异灵摆」在1回合只能发动1张。
-- ①：自己的灵摆区域没有卡存在的场合才能发动。从自己的额外卡组把2只卡名不同的表侧表示的「魔术师」灵摆怪兽加入手卡。
function c37803970.initial_effect(c)
	-- 「惊异灵摆」在1回合只能发动1张。①：自己的灵摆区域没有卡存在的场合才能发动。从自己的额外卡组把2只卡名不同的表侧表示的「魔术师」灵摆怪兽加入手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,37803970+EFFECT_COUNT_CODE_OATH)
	e1:SetCondition(c37803970.condition)
	e1:SetTarget(c37803970.target)
	e1:SetOperation(c37803970.activate)
	c:RegisterEffect(e1)
end
-- 卡片发动条件函数：检查tp自己的两个灵摆区域是否均为空。
function c37803970.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 检查tp的灵摆区0号位和1号位是否都没有卡片存在。
	return not Duel.GetFieldCard(tp,LOCATION_PZONE,0) and not Duel.GetFieldCard(tp,LOCATION_PZONE,1)
end
-- 卡片过滤函数：判断怪兽是否为表侧表示、卡名带有「魔术师」（0x98）、属于灵摆怪兽且可加入手卡。
function c37803970.thfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x98) and c:IsType(TYPE_PENDULUM) and c:IsAbleToHand()
end
-- 效果目标函数：发动时检查额外卡组满足条件的可选怪兽中至少有2种不同卡名，并登记从额外卡组加入2张卡到手卡的操作信息。
function c37803970.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		-- 获取tp额外卡组中所有满足thfilter条件（表侧表示、可回手的「魔术师」灵摆怪兽）的卡片组g。
		local g=Duel.GetMatchingGroup(c37803970.thfilter,tp,LOCATION_EXTRA,0,nil)
		return g:GetClassCount(Card.GetCode)>=2
	end
	-- 登记当前连锁的操作信息：预计从tp额外卡组将2张卡加入手卡（CATEGORY_TOHAND）。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,2,tp,LOCATION_EXTRA)
end
-- 效果处理函数：再次确认额外卡组满足条件的卡有2种以上不同卡名后，由tp选择2只卡名不同的怪兽加入手卡并向对方展示。
function c37803970.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 重新获取tp额外卡组中所有满足thfilter条件的卡片组g。
	local g=Duel.GetMatchingGroup(c37803970.thfilter,tp,LOCATION_EXTRA,0,nil)
	if g:GetClassCount(Card.GetCode)>=2 then
		-- 向tp发送选卡提示信息：请选择要加入手牌的卡。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
		-- 让tp从卡片组g中选出恰好2张满足aux.dncheck（卡名互不相同）的怪兽。
		local g1=g:SelectSubGroup(tp,aux.dncheck,false,2,2)
		-- 【脚本缺陷/YGO402】将选中的2只怪兽g1以效果原因（REASON_EFFECT）加入其持有者手卡。缺陷：所属发动型效果e1在activate中调用了Duel.SendtoHand且target中也登记了CATEGORY_TOHAND操作信息，但initial_effect中遗漏了e1:SetCategory(CATEGORY_TOHAND)；实战中依赖IsHasCategory(CATEGORY_TOHAND)检测效果分类的卡片或AI/提示逻辑可能漏判。正确写法应在e1注册前补充e1:SetCategory(CATEGORY_TOHAND)。
		Duel.SendtoHand(g1,nil,REASON_EFFECT)
		-- 将加入手卡的g1向对方玩家（1-tp）公开确认。
		Duel.ConfirmCards(1-tp,g1)
	end
end
