--守護獣セルケト
-- 效果：
-- 这张卡不能通常召唤。「守护兽 塞勒凯特」1回合1次在自己场上有「王家的神殿」存在的状态，从手卡·卡组把1只10星以上的怪兽除外的场合可以特殊召唤。
-- ①：1回合1次，自己主要阶段才能发动。把1张「王家的神殿」或者有那个卡名记述的魔法卡从卡组加入手卡。
-- ②：这张卡和对方怪兽进行战斗的伤害步骤开始时才能发动。那只对方怪兽破坏，这张卡的攻击力上升破坏的怪兽的原本攻击力一半数值。
local s,id,o=GetID()
-- 初始化卡片效果：记述「王家的神殿」、赋予苏生限制，并注册固有特召手续 e1、检索效果 e2 和战阶破坏加攻效果 e3
function s.initial_effect(c)
	-- 在卡片上记录记述了「王家的神殿」(29762407) 的卡名，供相关检索效果判定
	aux.AddCodeList(c,29762407)
	c:EnableReviveLimit()
	-- 这张卡不能通常召唤。「守护兽 塞勒凯特」1回合1次在自己场上有「王家的神殿」存在的状态，从手卡·卡组把1只10星以上的怪兽除外的场合可以特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"特殊召唤"
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_SPSUMMON_PROC)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	-- 设置特殊召唤手续 e1 的属性标志。【真实缺陷/YGO313】此处仅设置了 EFFECT_FLAG_UNCOPYABLE，遗漏了 EFFECT_FLAG_CANNOT_DISABLE。根据 ocgcore 的 card::set_special_summon_status（card.cpp:2530-2546），固有特召手续只有同时具备 EFFECT_FLAG_CANNOT_DISABLE 与 EFFECT_FLAG_UNCOPYABLE 才会清空 spsummon.reason_effect；缺失该标志会导致引擎将本次特召误判为由效果特殊召唤，并可能被无效效果影响。正确写法应为 e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)。
	e1:SetProperty(EFFECT_FLAG_UNCOPYABLE)
	e1:SetCondition(s.sprcon)
	e1:SetTarget(s.sprtg)
	e1:SetOperation(s.sprop)
	c:RegisterEffect(e1)
	-- ①：1回合1次，自己主要阶段才能发动。把1张「王家的神殿」或者有那个卡名记述的魔法卡从卡组加入手卡。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"检索"
	e2:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1)
	e2:SetTarget(s.thtg)
	e2:SetOperation(s.thop)
	c:RegisterEffect(e2)
	-- ②：这张卡和对方怪兽进行战斗的伤害步骤开始时才能发动。那只对方怪兽破坏，这张卡的攻击力上升破坏的怪兽的原本攻击力一半数值。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))  --"破坏"
	e3:SetCategory(CATEGORY_DESTROY+CATEGORY_ATKCHANGE)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_BATTLE_START)
	e3:SetTarget(s.destg)
	e3:SetOperation(s.desop)
	c:RegisterEffect(e3)
end
-- 固有特召代价过滤函数：筛选等级 10 以上且能作为代价表侧除外的怪兽
function s.cfilter(c,tp)
	return c:IsAbleToRemoveAsCost() and c:IsAbleToRemove(tp,POS_FACEUP,REASON_SPSUMMON) and c:IsLevelAbove(10)
end
-- 固有特召手续的成立条件：确认自己怪兽区有空位、手卡·卡组有 10 星以上可除外怪兽，且自己场上有表侧表示的「王家的神殿」
function s.sprcon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	-- 检查自己怪兽区是否存在至少 1 个空位
	return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查手卡或卡组中是否存在除自身外至少 1 只等级 10 以上且可作为代价除外的怪兽
		and Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_HAND+LOCATION_DECK,0,1,c,tp)
		-- 检查自己场上是否存在表侧表示的「王家的神殿」(29762407)
		and Duel.IsExistingMatchingCard(aux.AND(Card.IsFaceup,Card.IsCode),tp,LOCATION_ONFIELD,0,1,nil,29762407)
end
-- 固有特召手续的目标选择函数：让玩家从手卡·卡组选择 1 只符合条件的 10 星以上怪兽并暂存于 LabelObject
function s.sprtg(e,tp,eg,ep,ev,re,r,rp,chk,c)
	-- 获取手卡和卡组中除自身外所有满足条件的 10 星以上怪兽组 g
	local g=Duel.GetMatchingGroup(s.cfilter,tp,LOCATION_HAND+LOCATION_DECK,0,c,tp)
	-- 提示玩家 tp 选择要除外的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	local tc=g:SelectUnselect(nil,tp,false,true,1,1)
	if tc then
		e:SetLabelObject(tc)
		return true
	else return false end
end
-- 固有特召手续的处理函数：将选中的怪兽以表侧表示除外（原因 REASON_SPSUMMON）
function s.sprop(e,tp,eg,ep,ev,re,r,rp,c)
	local g=e:GetLabelObject()
	-- 将 LabelObject 中选中的怪兽 g 以表侧表示除外作为特殊召唤代价
	Duel.Remove(g,POS_FACEUP,REASON_SPSUMMON)
end
-- ①效果的检索过滤函数：筛选卡组中「王家的神殿」或记述了该卡名的魔法卡，且可加入手卡
function s.thfilter(c)
	-- 检查卡 c 是否为「王家的神殿」(29762407)，或者记述了「王家的神殿」的魔法卡，且可加入手卡
	return (c:IsCode(29762407) or aux.IsCodeListed(c,29762407) and c:IsType(TYPE_SPELL)) and c:IsAbleToHand()
end
-- ①效果的发动检查与操作信息设置：确认卡组存在符合条件的检索目标
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己卡组中是否存在至少 1 张符合条件的卡片
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 设置操作信息：预计从自己卡组将 1 张卡加入手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- ①效果的处理函数：从卡组选 1 张符合条件的卡加入手卡并向对方确认
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 提示玩家 tp 选择要加入手卡的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让玩家 tp 从自己卡组选择 1 张符合条件的卡
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if #g>0 then
		-- 将选中的卡片组 g 加入持有者手卡
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 将加入手卡的卡片组 g 展示给对方确认
		Duel.ConfirmCards(1-tp,g)
	end
end
-- ②效果的发动检查：确认存在对方战斗对象并保存至 LabelObject，设置破坏操作信息
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	local tc=e:GetHandler():GetBattleTarget()
	if chk==0 then return tc and tc:IsControler(1-tp) end
	e:SetLabelObject(tc)
	-- 设置操作信息：预计破坏战斗对象的对方怪兽 tc（1 只）
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,tc,1,0,0)
end
-- ②效果的处理函数：若对象对方怪兽仍与战斗相关且处于对方控制下，则将其破坏并使自身上升其原本攻击力一半的攻击力
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=e:GetLabelObject()
	-- 校验战斗对象 tc 仍与战斗相关、为对方怪兽并执行效果破坏，确认破坏成功
	if tc and tc:IsRelateToBattle() and tc:IsType(TYPE_MONSTER) and tc:IsControler(1-tp) and Duel.Destroy(tc,REASON_EFFECT)~=0
		and c:IsFaceup() and c:IsRelateToEffect(e) then
		local atk=tc:GetTextAttack()
		if atk<0 then atk=0 end
		if atk>0 then
			-- 这张卡的攻击力上升破坏的怪兽的原本攻击力一半数值（向上取整 math.ceil(atk/2)）。
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_UPDATE_ATTACK)
			e1:SetValue(math.ceil(atk/2))
			e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE)
			c:RegisterEffect(e1)
		end
	end
end
