--滅亡き闇 ヴェイドス
-- 效果：
-- 「灭亡龙 威多释」＋9星以下的炎族怪兽2只以上
-- 这个卡名的③的效果1回合只能使用1次。
-- ①：这张卡融合召唤的场合才能发动。对方场上的魔法·陷阱卡全部破坏。
-- ②：只要这张卡在怪兽区域存在，这张卡不会被效果破坏，对方不能把这张卡作为怪兽的效果的对象。
-- ③：对方把场上的魔法·陷阱·怪兽的效果发动时，把自己场上1张表侧表示的「灰灭」卡送去墓地才能发动。那张卡破坏。
local s,id,o=GetID()
-- 初始化「灭亡之暗 威多释」的效果：设置融合素材、苏生限制，注册对象与效破抗性、融合召唤时炸魔陷及对方场上发效果时破坏该卡的诱发即时效果
function s.initial_effect(c)
	-- 指定融合素材为「灭亡龙 威多释」（78783557）加 2 只以上 9 星以下的炎族怪兽，允许融合代用品与简易融合等参数设定
	aux.AddFusionProcCodeFunRep(c,78783557,s.ffilter,2,127,true,true)
	c:EnableReviveLimit()
	-- ②：只要这张卡在怪兽区域存在，对方不能把这张卡作为怪兽的效果的对象。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
	e1:SetRange(LOCATION_MZONE)
	e1:SetValue(s.efilter)
	c:RegisterEffect(e1)
	-- ②：只要这张卡在怪兽区域存在，这张卡不会被效果破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	e2:SetValue(1)
	c:RegisterEffect(e2)
	-- ①：这张卡融合召唤的场合才能发动。对方场上的魔法·陷阱卡全部破坏。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))  --"破坏魔法陷阱"
	e3:SetCategory(CATEGORY_DESTROY)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCondition(s.descon)
	e3:SetTarget(s.destg)
	e3:SetOperation(s.desop)
	c:RegisterEffect(e3)
	-- 这个卡名的③的效果1回合只能使用1次。③：对方把场上的魔法·陷阱·怪兽的效果发动时，把自己场上1张表侧表示的「灰灭」卡送去墓地才能发动。那张卡破坏。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,2))  --"破坏发动效果的卡"
	e4:SetCategory(CATEGORY_DESTROY)
	e4:SetType(EFFECT_TYPE_QUICK_O)
	e4:SetCode(EVENT_CHAINING)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCountLimit(1,id)
	e4:SetCondition(s.descon2)
	e4:SetCost(s.descost2)
	e4:SetTarget(s.destg2)
	e4:SetOperation(s.desop2)
	c:RegisterEffect(e4)
end
-- 融合素材过滤函数：9 星以下（IsLevelBelow(9)）且种族为炎族（RACE_PYRO）的怪兽
function s.ffilter(c)
	return c:IsLevelBelow(9) and c:IsRace(RACE_PYRO)
end
-- 抗性过滤函数：判定对方发动的怪兽效果（不能成为其对象）
function s.efilter(e,re,rp)
	return re:IsActiveType(TYPE_MONSTER) and e:GetHandlerPlayer()~=re:GetHandlerPlayer()
end
-- ①效果的发动条件：检查这张卡是否为融合召唤登场
function s.descon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_FUSION)
end
-- 过滤函数：判断卡片是否为魔法卡或陷阱卡
function s.desfilter(c)
	return c:IsType(TYPE_SPELL+TYPE_TRAP)
end
-- ①效果的发动检查与信息设置：确认对方场上存在魔法·陷阱卡，登记全部破坏的操作信息并提示对方
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 检查对方场上（LOCATION_ONFIELD）是否存在至少1张魔法·陷阱卡
	if chk==0 then return Duel.IsExistingMatchingCard(s.desfilter,tp,0,LOCATION_ONFIELD,1,nil) end
	-- 获取对方场上所有魔法·陷阱卡组成的卡片组
	local sg=Duel.GetMatchingGroup(s.desfilter,tp,0,LOCATION_ONFIELD,nil)
	-- 设置破坏操作信息，预计破坏对方场上全部魔法·陷阱卡
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,sg,sg:GetCount(),0,0)
	-- 向对方提示发动了“破坏魔法陷阱”效果
	Duel.Hint(HINT_OPSELECTED,1-tp,aux.Stringid(id,1))  --"破坏魔法陷阱"
end
-- ①效果的处理函数：获取对方场上所有魔法·陷阱卡并全部破坏
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 处理时重新获取对方场上所有魔法·陷阱卡组成的卡片组
	local sg=Duel.GetMatchingGroup(s.desfilter,tp,0,LOCATION_ONFIELD,nil)
	-- 以效果破坏（REASON_EFFECT）方式破坏所获取的全部对方魔法·陷阱卡
	Duel.Destroy(sg,REASON_EFFECT)
end
-- ③效果的发动条件：触发效果的卡在场上、与该连锁有关联，且发动者为对方
function s.descon2(e,tp,eg,ep,ev,re,r,rp)
	return re:GetHandler():IsOnField() and re:GetHandler():IsRelateToEffect(re)
		-- 【误报/防御性风格建议 YGO104】此函数用于 EVENT_CHAINING 时点，经核对 ocgcore 源码 processor.cpp:4286，该事件的 rp 固定取自连锁的 triggering_player（实际发动玩家，恒为 0 或 1），不可能为 PLAYER_NONE，因此此处 rp~=tp 与 rp==1-tp 等价，不构成真实缺陷（仅按代码规范建议统一写作 rp==1-tp）。
		and rp~=tp
end
-- ③效果的代价过滤函数：表侧表示、卡名含有「灰灭」（0x1ad）且可作为代价送去墓地的卡
function s.costfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x1ad) and c:IsAbleToGraveAsCost()
end
-- ③效果的发动代价：选择自己场上1张符合条件的「灰灭」卡（排除触发连锁的卡本身）并送去墓地
function s.descost2(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己场上是否存在至少1张可作为代价送去墓地的表侧表示「灰灭」卡（排除触发效果的卡本身）
	if chk==0 then return Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_ONFIELD,0,1,re:GetHandler()) end
	-- 向控制者发送提示消息“请选择要送去墓地的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让控制者选择自己场上1张表侧表示「灰灭」卡作为代价（排除触发效果的卡本身）
	local g=Duel.SelectMatchingCard(tp,s.costfilter,tp,LOCATION_ONFIELD,0,1,1,re:GetHandler())
	-- 以代价原因（REASON_COST）将所选「灰灭」卡送去墓地
	Duel.SendtoGrave(g,REASON_COST)
end
-- ③效果的发动检查与信息设置：确认触发效果的卡可被破坏，登记操作信息并提示对方
function s.destg2(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return re:GetHandler():IsDestructable() end
	-- 设置破坏操作信息，对象为触发本次连锁的卡片组 eg
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,1,0,0)
	-- 向对方提示发动了“破坏发动效果的卡”效果
	Duel.Hint(HINT_OPSELECTED,1-tp,aux.Stringid(id,2))  --"破坏发动效果的卡"
end
-- ③效果的处理函数：若触发效果的卡仍与原连锁有关联，则将其破坏
function s.desop2(e,tp,eg,ep,ev,re,r,rp)
	if re:GetHandler():IsRelateToEffect(re) then
		-- 以效果破坏（REASON_EFFECT）方式破坏触发连锁的卡 eg
		Duel.Destroy(eg,REASON_EFFECT)
	end
end
