--巨神竜の遺跡
-- 效果：
-- ①：自己场上有7·8星的龙族怪兽存在，从墓地以外有怪兽特殊召唤的场合发动。那些怪兽的效果直到回合结束时无效化。
-- ②：1回合1次，把这张卡以外的自己场上1张表侧表示的卡送去墓地才能发动。在自己场上把1只「巨龙衍生物」（龙族·光·1星·攻/守0）特殊召唤。
-- ③：这张卡在墓地存在的场合，把自己的手卡·场上1只7·8星的龙族怪兽送去墓地才能发动。这张卡加入手卡。
function c69868555.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- ①：自己场上有7·8星的龙族怪兽存在，从墓地以外有怪兽特殊召唤的场合发动。那些怪兽的效果直到回合结束时无效化。（真实缺陷 YGO307：disop 中赋予的 EFFECT_DISABLE_EFFECT 缺少 SetValue(RESET_TURN_SET)，详见第 72 行）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(69868555,0))
	e2:SetCategory(CATEGORY_DISABLE)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCondition(c69868555.discon)
	e2:SetTarget(c69868555.distg)
	e2:SetOperation(c69868555.disop)
	c:RegisterEffect(e2)
	-- ②：1回合1次，把这张卡以外的自己场上1张表侧表示的卡送去墓地才能发动。在自己场上把1只「巨龙衍生物」（龙族·光·1星·攻/守0）特殊召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(69868555,1))
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetCountLimit(1)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCost(c69868555.tkcost)
	e3:SetTarget(c69868555.tktg)
	e3:SetOperation(c69868555.tkop)
	c:RegisterEffect(e3)
	-- ③：这张卡在墓地存在的场合，把自己的手卡·场上1只7·8星的龙族怪兽送去墓地才能发动。这张卡加入手卡。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(69868555,2))
	e4:SetCategory(CATEGORY_TOHAND)
	e4:SetType(EFFECT_TYPE_IGNITION)
	e4:SetRange(LOCATION_GRAVE)
	e4:SetCost(c69868555.thcost)
	e4:SetTarget(c69868555.thtg)
	e4:SetOperation(c69868555.thop)
	c:RegisterEffect(e4)
end
-- 过滤触发对象：不是从墓地特殊召唤的怪兽，或者原本是陷阱卡的陷阱怪兽（按规则视为非墓地特殊召唤处理）
function c69868555.cfilter(c)
	return not c:IsSummonLocation(LOCATION_GRAVE) or (c:GetOriginalType()&TYPE_TRAP~=0)
end
-- 过滤自己场上的存在条件怪兽：表侧表示、龙族、等级为7或8，且不包含在本次特殊召唤事件组 eg 中
function c69868555.dfilter(c,eg)
	return c:IsFaceup() and c:IsRace(RACE_DRAGON) and c:IsLevel(7,8) and not eg:IsContains(c)
end
-- 效果①的发动条件：本次特招事件中存在非墓地特招的怪兽，且自己场上原本就存在表侧7·8星龙族怪兽
function c69868555.discon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查 eg 中有至少1只符合 cfilter 的怪兽，同时自己怪兽区存在 eg 以外的表侧7·8星龙族怪兽
	return eg:IsExists(c69868555.cfilter,1,nil) and Duel.IsExistingMatchingCard(c69868555.dfilter,tp,LOCATION_MZONE,0,1,nil,eg)
end
-- 效果①的目标函数：利用 FlagEffect（RESET_CHAIN）防止同一连锁内重复触发，并将符合条件的特招怪兽设为广义对象
function c69868555.distg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():GetFlagEffect(69868555)==0 end
	e:GetHandler():RegisterFlagEffect(69868555,RESET_CHAIN,0,1)
	local g=eg:Filter(c69868555.cfilter,nil)
	-- 将符合 cfilter 的特招怪兽组 g 设为本效果的广义对象（不取对象）
	Duel.SetTargetCard(g)
	-- 登记连锁操作信息：预计使 g 中所有怪兽的效果无效
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,g,g:GetCount(),0,0)
end
-- 过滤结算时实际无效化的怪兽：表侧表示的效果怪兽、符合 cfilter 且仍与本效果保持联系
function c69868555.filter(c,e)
	return c:IsFaceup() and c:IsType(TYPE_EFFECT) and c69868555.cfilter(c) and c:IsRelateToEffect(e)
end
-- 效果①的结算函数：遍历仍保持联系的效果怪兽，分别赋予直到回合结束的 EFFECT_DISABLE 与 EFFECT_DISABLE_EFFECT
function c69868555.disop(e,tp,eg,ep,ev,re,r,rp)
	local g=eg:Filter(c69868555.filter,nil,e)
	local tc=g:GetFirst()
	while tc do
		-- 那些怪兽的效果直到回合结束时无效化。（赋予 EFFECT_DISABLE 使场上持续效果无效）
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
		-- 那些怪兽的效果直到回合结束时无效化。（赋予 EFFECT_DISABLE_EFFECT 使发动效果无效；真实缺陷 YGO307：缺少 SetValue(RESET_TURN_SET)）
		local e2=Effect.CreateEffect(e:GetHandler())
		e2:SetType(EFFECT_TYPE_SINGLE)
		-- 【真实脚本缺陷 YGO307】单卡无效化效果 e2（EFFECT_DISABLE_EFFECT）缺少 `e2:SetValue(RESET_TURN_SET)`。依据 ocgcore/processor.cpp（2060/4109行），怪兽发动效果时引擎会读取该 EFFECT_DISABLE_EFFECT 的 value 作为新建 EFFECT_DISABLE_CHAIN 的 reset_flag（`RESET_EVENT | deffect->get_value()` 或含 `RESET_CHAIN`）。缺少 SetValue(RESET_TURN_SET) 时 value 为 0，若该怪兽发动效果后被连锁盖覆为里侧表示，其已发动效果的无效状态不会正确重置。修复：补充 `e2:SetValue(RESET_TURN_SET)`。
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e2)
		tc=g:GetNext()
	end
end
-- 过滤效果②的代价卡：表侧表示且可以作为代价送去墓地
function c69868555.tkcostfilter(c)
	return c:IsFaceup() and c:IsAbleToGraveAsCost()
end
-- 效果②的发动代价：主怪区已满时限定从自己怪兽区选1张其他表侧卡，否则从自己场上选1张其他表侧卡送去墓地
function c69868555.tkcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取自己主要怪兽区当前可用空位数
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	local loc=LOCATION_ONFIELD
	if ft==0 then loc=LOCATION_MZONE end
	-- 检查满足 ft>-1（满场时要求从怪兽区送墓以腾出空位）且场上存在除本卡外符合 tkcostfilter 的卡
	if chk==0 then return ft>-1 and Duel.IsExistingMatchingCard(c69868555.tkcostfilter,tp,loc,0,1,e:GetHandler()) end
	-- 向自己提示“请选择要送去墓地的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让自己在指定区域选择1张本卡以外的表侧表示可送墓卡
	local g=Duel.SelectMatchingCard(tp,c69868555.tkcostfilter,tp,loc,0,1,1,e:GetHandler())
	-- 以代价原因将所选卡送去墓地
	Duel.SendtoGrave(g,REASON_COST)
end
-- 效果②的目标函数：检查自己能否特殊召唤「巨龙衍生物」（69868556，龙族·光·1星·攻守0）
function c69868555.tktg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查玩家是否可以特殊召唤「巨龙衍生物」（龙族·光·1星·攻0/守0）
	if chk==0 then return Duel.IsPlayerCanSpecialSummonMonster(tp,69868556,0,TYPES_TOKEN_MONSTER,0,0,1,RACE_DRAGON,ATTRIBUTE_LIGHT) end
	-- 登记连锁操作信息：预计生成1只衍生物
	Duel.SetOperationInfo(0,CATEGORY_TOKEN,nil,1,0,0)
	-- 登记连锁操作信息：预计特殊召唤1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,0,0)
end
-- 效果②的结算函数：确认空位、本卡仍在场且能特招衍生物后，生成并表侧特殊召唤1只「巨龙衍生物」
function c69868555.tkop(e,tp,eg,ep,ev,re,r,rp)
	-- 结算时检查自己怪兽区仍有空位且本卡仍与本效果保持联系，否则中止
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 or not e:GetHandler():IsRelateToEffect(e) then return end
	-- 结算时再次确认玩家当前仍可特殊召唤「巨龙衍生物」
	if not Duel.IsPlayerCanSpecialSummonMonster(tp,69868556,0,TYPES_TOKEN_MONSTER,0,0,1,RACE_DRAGON,ATTRIBUTE_LIGHT) then return end
	-- 为自己创建1只「巨龙衍生物」（69868556）卡片实例
	local token=Duel.CreateToken(tp,69868556)
	-- 将创建的「巨龙衍生物」以表侧表示特殊召唤到自己场上
	Duel.SpecialSummon(token,0,tp,tp,false,false,POS_FACEUP)
end
-- 过滤效果③的代价卡：龙族、等级7或8、可作为代价送去墓地，且在手卡或场上表侧表示
function c69868555.thcostfilter(c)
	return c:IsRace(RACE_DRAGON) and c:IsLevel(7,8) and c:IsAbleToGraveAsCost()
		and (c:IsLocation(LOCATION_HAND) or c:IsFaceup())
end
-- 效果③的发动代价：从自己手卡或自己场上选择1只表侧表示的7·8星龙族怪兽作为代价送去墓地
function c69868555.thcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己手卡或怪兽区中是否存在至少1只满足 thcostfilter 的怪兽（排除本卡自身）
	if chk==0 then return Duel.IsExistingMatchingCard(c69868555.thcostfilter,tp,LOCATION_MZONE+LOCATION_HAND,0,1,e:GetHandler()) end
	-- 向自己提示“请选择要送去墓地的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让自己在手卡或怪兽区中选择1只满足 thcostfilter 的怪兽
	local g=Duel.SelectMatchingCard(tp,c69868555.thcostfilter,tp,LOCATION_MZONE+LOCATION_HAND,0,1,1,e:GetHandler())
	-- 以代价原因将所选怪兽送去墓地
	Duel.SendtoGrave(g,REASON_COST)
end
-- 效果③的目标函数：检查墓地的本卡能否加入手卡并登记操作信息
function c69868555.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToHand() end
	-- 登记连锁操作信息：预计将本卡自身加入手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,e:GetHandler(),1,0,0)
end
-- 效果③的结算函数：若本卡仍在墓地且与效果保持联系，将其加入手卡并给对方确认
function c69868555.thop(e,tp,eg,ep,ev,re,r,rp)
	if e:GetHandler():IsRelateToEffect(e) then
		-- 以效果原因将本卡从墓地加入持有者手卡
		Duel.SendtoHand(e:GetHandler(),nil,REASON_EFFECT)
		-- 将加入手卡的本卡展示给对方确认
		Duel.ConfirmCards(1-tp,e:GetHandler())
	end
end
