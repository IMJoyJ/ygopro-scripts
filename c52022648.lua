--妖精伝姫－シンデレラ
-- 效果：
-- ①：只要这张卡在怪兽区域存在，双方不能把场上的其他怪兽作为魔法卡的效果的对象。
-- ②：1回合1次，从手卡丢弃1张魔法卡才能发动。把这张卡可以装备的1张装备魔法卡从自己的手卡·卡组·墓地装备。那张装备魔法卡在结束阶段回到手卡。
function c52022648.initial_effect(c)
	-- ①：只要这张卡在怪兽区域存在，双方不能把场上的其他怪兽作为魔法卡的效果的对象。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE+EFFECT_FLAG_SET_AVAILABLE)
	e1:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
	e1:SetTarget(c52022648.tglimit)
	e1:SetValue(c52022648.tgval)
	c:RegisterEffect(e1)
	-- ②：1回合1次，从手卡丢弃1张魔法卡才能发动。把这张卡可以装备的1张装备魔法卡从自己的手卡·卡组·墓地装备。那张装备魔法卡在结束阶段回到手卡。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(52022648,0))
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetCountLimit(1)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCost(c52022648.eqcost)
	e2:SetTarget(c52022648.eqtg)
	e2:SetOperation(c52022648.eqop)
	c:RegisterEffect(e2)
end
-- 效果①的目标筛选函数：适用范围为场上除这张卡自身以外的所有怪兽
function c52022648.tglimit(e,c)
	return c~=e:GetHandler()
end
-- 效果①的限制判定函数：禁止成为魔法卡效果的对象
function c52022648.tgval(e,re,rp)
	return re:IsActiveType(TYPE_SPELL)
end
-- 发动代价过滤函数：手卡中可丢弃的魔法卡，且在排除自身后手卡·卡组·墓地仍存在可装备给辛德瑞拉的装备魔法卡
function c52022648.costfilter(c,ec,tp)
	return c:IsType(TYPE_SPELL) and c:IsDiscardable()
		-- 在手卡·卡组·墓地中检查排除当前待丢弃卡 c 后，是否存在可装备给 ec 的装备魔法卡
		and Duel.IsExistingMatchingCard(c52022648.eqfilter,tp,LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE,0,1,c,ec)
end
-- 效果②的发动代价函数：检查并从手卡丢弃1张魔法卡
function c52022648.eqcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查：确认手卡中存在至少1张满足 costfilter 的魔法卡
	if chk==0 then return Duel.IsExistingMatchingCard(c52022648.costfilter,tp,LOCATION_HAND,0,1,nil,e:GetHandler(),tp) end
	-- 让玩家从手卡选择1张满足 costfilter 的魔法卡作为代价丢弃
	Duel.DiscardHand(tp,c52022648.costfilter,1,1,REASON_COST+REASON_DISCARD,nil,e:GetHandler(),tp)
end
-- 装备魔法过滤函数：判定卡片是否为装备魔法且可装备给 ec。【真实脚本缺陷 YGO382 根源】缺少 not c:IsForbidden() 校验，若某装备魔法卡受到「禁止令」等禁止效果影响仍可能被选出并尝试装备
function c52022648.eqfilter(c,ec)
	return c:IsType(TYPE_EQUIP) and c:CheckEquipTarget(ec)
end
-- 效果②的目标函数：发动时检查自己魔法与陷阱区域是否有空位
function c52022648.eqtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查：确认自己魔陷区至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0 end
end
-- 效果②的处理函数：从手卡·卡组·墓地（受王家长眠之谷限制）选择1张可装备的装备魔法装备给自身，并为其附加结束阶段回手效果。【真实脚本缺陷 YGO382】eqfilter 缺少 not c:IsForbidden() 校验，且 Duel.Equip 前未排除受禁止令影响的卡
function c52022648.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 处理时复检：若自己魔陷区无空位、自身为里侧表示或与本效果失去联系，则不进行后续处理
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 or c:IsFacedown() or not c:IsRelateToEffect(e) then return end
	-- 向发动玩家提示选择要装备的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 从自己的手卡·卡组·墓地选择1张满足装备条件且不受王家长眠之谷影响的装备魔法卡
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(c52022648.eqfilter),tp,LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil,c)
	local tc=g:GetFirst()
	if tc then
		-- 【真实脚本缺陷 YGO382】将选中的装备魔法卡装备给自身。缺陷：ocgcore 的 field::equip 与 CheckEquipTarget 均不检查 STATUS_FORBIDDEN，且 eqfilter 与本处均缺少 not c:IsForbidden() 校验，违背「禁止令」裁定（fid=14185/14310），受禁止的场外装备魔法卡仍可能被强行装备到场上；应在 eqfilter 中补充 and not c:IsForbidden()
		Duel.Equip(tp,tc,c)
		-- 那张装备魔法卡在结束阶段回到手卡。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e1:SetCode(EVENT_PHASE+PHASE_END)
		e1:SetCountLimit(1)
		e1:SetRange(LOCATION_SZONE)
		e1:SetOperation(c52022648.thop)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
	end
end
-- 延迟回手处理函数：将那张装备魔法卡返回持有者手卡
function c52022648.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 将挂有此效果的装备魔法卡因效果送回持有者手卡
	Duel.SendtoHand(e:GetHandler(),nil,REASON_EFFECT)
end
