--炎の剣域
-- 效果：
-- ①：在自己的战士族·炎属性怪兽的召唤成功时对方不能把卡的效果发动。
-- ②：1回合1次，从自己的手卡·场上（表侧表示）把1只怪兽送去墓地才能发动。从额外卡组把1只「炎之剑士」当作融合召唤作特殊召唤。
-- ③：1回合1次，怪兽的攻击宣言时，以自己场上1只战士族怪兽为对象才能发动。那只怪兽的攻击力直到回合结束时下降1000，那只怪兽以外的自己场上的全部怪兽的攻击力直到回合结束时上升1000。
local s,id,o=GetID()
-- 【真实缺陷/YGO252】卡文①明确限定「在自己的战士族·炎属性怪兽的召唤成功时对方不能把卡的效果发动」，但脚本中未出现常量 ATTRIBUTE_FIRE；具体在第86行 s.limfilter 仅判定 c:IsSummonPlayer(tp) and c:IsRace(RACE_WARRIOR)，漏掉了 and c:IsAttribute(ATTRIBUTE_FIRE)。实际影响：召唤任何非炎属性的战士族怪兽成功时也会错误地封锁对方发动卡的效果。正确思路：在 s.limfilter 中补充 and c:IsAttribute(ATTRIBUTE_FIRE)
function s.initial_effect(c)
	-- 记录卡片「炎之剑士」(45231177) 的卡名关联列表
	aux.AddCodeList(c,45231177)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- ②：1回合1次，从自己的手卡·场上（表侧表示）把1只怪兽送去墓地才能发动。从额外卡组把1只「炎之剑士」当作融合召唤作特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))  --"融合召唤「炎之剑士」"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_FUSION_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1)
	e2:SetCost(s.spcost)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
	-- ①：在自己的战士族·炎属性怪兽的召唤成功时对方不能把卡的效果发动。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e3:SetCode(EVENT_SUMMON_SUCCESS)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCondition(s.limcon)
	e3:SetOperation(s.limop)
	c:RegisterEffect(e3)
	-- 配合 e3 在连锁串结束时（EVENT_CHAIN_END）继续落实①效果的封锁限制
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e4:SetRange(LOCATION_SZONE)
	e4:SetCode(EVENT_CHAIN_END)
	e4:SetOperation(s.limop2)
	c:RegisterEffect(e4)
	-- ③：1回合1次，怪兽的攻击宣言时，以自己场上1只战士族怪兽为对象才能发动。那只怪兽的攻击力直到回合结束时下降1000，那只怪兽以外的自己场上的全部怪兽的攻击力直到回合结束时上升1000。
	local e5=Effect.CreateEffect(c)
	e5:SetDescription(aux.Stringid(id,1))  --"下降怪兽攻击力并上升其他怪兽攻击力"
	e5:SetCategory(CATEGORY_ATKCHANGE)
	e5:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e5:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e5:SetCode(EVENT_ATTACK_ANNOUNCE)
	e5:SetRange(LOCATION_SZONE)
	e5:SetCountLimit(1)
	e5:SetTarget(s.atktg)
	e5:SetOperation(s.atkop)
	c:RegisterEffect(e5)
end
s.fusion_effect=true
-- 定义②效果代价过滤函数：检查手卡或场上表侧表示的怪兽能否作为代价送去墓地，且送去后额外卡组仍有可融合召唤的「炎之剑士」
function s.cfilter(c,e,tp)
	return c:IsFaceupEx() and c:IsAbleToGraveAsCost() and c:IsType(TYPE_MONSTER)
		-- 检查把候选卡 mc 送去墓地后，额外卡组是否存在满足 s.filter 条件且有可用格子出场的「炎之剑士」
		and Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_EXTRA,0,1,nil,e,tp,c)
end
-- ②效果发动代价函数：标记 e:SetLabel(100) 以免 target 阶段重复检查，确认必需融合素材限制后从手卡·场上表侧表示选择1只怪兽送去墓地
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	e:SetLabel(100)
	-- 检查是否存在必须作为融合素材的怪兽限制（此处不指定具体素材）
	if chk==0 then return aux.MustMaterialCheck(nil,tp,EFFECT_MUST_BE_FMATERIAL)
		-- 检查自己主要怪兽区或手卡中是否存在至少1只满足 s.cfilter 条件的怪兽
		and Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_MZONE+LOCATION_HAND,0,1,nil,e,tp) end
	-- 向自己发送选择提示信息：请选择要送去墓地的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让玩家从自己主要怪兽区或手卡选择1只满足 s.cfilter 条件的怪兽放入卡片组 g
	local g=Duel.SelectMatchingCard(tp,s.cfilter,tp,LOCATION_MZONE+LOCATION_HAND,0,1,1,nil,e,tp)
	-- 以代价为原因将选中的怪兽 g 送去墓地（不视为融合素材）
	Duel.SendtoGrave(g,REASON_COST)
end
-- 定义额外卡组特召目标过滤函数：筛选「炎之剑士」融合怪兽、满足当作融合召唤特召的条件且有可用额外出场格子
function s.filter(c,e,tp,mc)
	return c:IsType(TYPE_FUSION) and c:IsCode(45231177) and c:CheckFusionMaterial()
		-- 检查候选卡能否以融合召唤方式被特殊召唤，且假设 mc 离场后仍有可用的额外怪兽召唤格子
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false) and Duel.GetLocationCountFromEx(tp,tp,mc,c)>0
end
-- ②效果目标与操作信息设置：若来自 cost 检查则直接放行，否则独立检查融合素材限制与额外卡组目标，并登记特殊召唤操作信息
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		if e:GetLabel()==100 then return true end
		e:SetLabel(0)
		-- 非代价路径下的必需融合素材检查
		return aux.MustMaterialCheck(nil,tp,EFFECT_MUST_BE_FMATERIAL)
			-- 检查额外卡组中是否存在满足 s.filter 条件的「炎之剑士」
			and Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_EXTRA,0,1,nil,e,tp,nil)
	end
	-- 设置当前连锁的操作信息：预计从自己额外卡组特殊召唤1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
-- ②效果处理：检查必需融合素材限制后从额外卡组选择1只「炎之剑士」，清空素材记录后当作融合召唤作特殊召唤并完成正规召唤程序
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 效果处理时再次确认必需融合素材限制，不满足则终止处理
	if not aux.MustMaterialCheck(nil,tp,EFFECT_MUST_BE_FMATERIAL) then return end
	-- 向自己发送选择提示信息：请选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从自己额外卡组选择1只满足 s.filter 条件的「炎之剑士」
	local g=Duel.SelectMatchingCard(tp,s.filter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp,nil)
	local tc=g:GetFirst()
	if not tc then return end
	tc:SetMaterial(nil)
	-- 以融合召唤方式、表侧表示将选中的「炎之剑士」特殊召唤到自己场上
	Duel.SpecialSummon(tc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)
	tc:CompleteProcedure()
end
-- 【真实缺陷/YGO252】①效果召唤怪兽过滤函数：此处仅判断召唤者为自己及种族为战士族(RACE_WARRIOR)，漏掉了炎属性(ATTRIBUTE_FIRE)判定，导致召唤非炎属性战士族怪兽也会错误触发对方不能发动效果的封锁；正确写法应改为 return c:IsSummonPlayer(tp) and c:IsRace(RACE_WARRIOR) and c:IsAttribute(ATTRIBUTE_FIRE)
function s.limfilter(c,tp)
	return c:IsSummonPlayer(tp) and c:IsRace(RACE_WARRIOR)
end
-- ①效果触发条件：EVENT_SUMMON_SUCCESS 的召唤卡组 eg 中存在满足 s.limfilter 的怪兽
function s.limcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.limfilter,1,nil,tp)
end
-- ①效果处理：若当前不在连锁中则立即施加直到连锁结束的封锁；若处于连锁1处理中，则先打标记并注册临时监听效果等待连锁串结束后再施加封锁
function s.limop(e,tp,eg,ep,ev,re,r,rp)
	-- 判断当前是否不在连锁处理中（Duel.GetCurrentChain()==0）
	if Duel.GetCurrentChain()==0 then
		-- 设置对方不能连锁发动卡的效果，直到当前连锁结束
		Duel.SetChainLimitTillChainEnd(s.chainlm)
	-- 判断当前是否正在处理连锁1（如通常召唤发生于连锁1效果处理中）
	elseif Duel.GetCurrentChain()==1 then
		e:GetHandler():RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD,0,1)
		-- 为当前处于连锁1处理中的情况注册临时监听效果（EVENT_CHAINING 与 EVENT_BREAK_EFFECT），以在插入新连锁或中断时清除标记，并在连锁结束时若标记仍在则对对方施加不能发动效果的限制
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e1:SetCode(EVENT_CHAINING)
		e1:SetOperation(s.resetop)
		-- 注册监听 EVENT_CHAINING 的临时场地效果 e1
		Duel.RegisterEffect(e1,tp)
		local e2=e1:Clone()
		e2:SetCode(EVENT_BREAK_EFFECT)
		e2:SetReset(RESET_CHAIN)
		-- 注册监听 EVENT_BREAK_EFFECT 的临时场地效果 e2（当连锁结束自动重置）
		Duel.RegisterEffect(e2,tp)
	end
end
-- 临时监听处理：一旦在后续连锁时机插入新连锁或中断，则清除标记并重置该监听效果
function s.resetop(e,tp,eg,ep,ev,re,r,rp)
	e:GetHandler():ResetFlagEffect(id)
	e:Reset()
end
-- 连锁串结束时（EVENT_CHAIN_END）的处理：若卡片上仍留有标记，则施加直到连锁结束的对方不能发动效果限制，并清除标记
function s.limop2(e,tp,eg,ep,ev,re,r,rp)
	if e:GetHandler():GetFlagEffect(id)~=0 then
		-- 设置直到连锁结束的连锁限制，使用 s.chainlm 判断允许发动的玩家
		Duel.SetChainLimitTillChainEnd(s.chainlm)
	end
	e:GetHandler():ResetFlagEffect(id)
end
-- 连锁限制判定函数：仅允许发起召唤的玩家自己(tp==rp)发动卡的效果，阻止对方发动
function s.chainlm(e,rp,tp)
	return tp==rp
end
-- ③效果对象过滤函数：表侧表示、战士族且攻击力在1000以上（与官方裁定一致）
function s.atkfilter(c)
	return c:IsFaceup() and c:IsRace(RACE_WARRIOR) and c:IsAttackAbove(1000)
end
-- ③效果目标函数：检查并选取自己场上1只满足 s.atkfilter 条件的战士族怪兽作为对象
function s.atktg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and s.atkfilter(chkc) end
	-- 发动前检查（chk==0）：确认自己主要怪兽区是否存在至少1只可作为对象且满足 s.atkfilter 的怪兽
	if chk==0 then return Duel.IsExistingTarget(s.atkfilter,tp,LOCATION_MZONE,0,1,nil) end
	-- 向自己发送选择提示信息：请选择表侧表示的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让玩家从自己主要怪兽区选择1只满足 s.atkfilter 条件的怪兽作为对象
	Duel.SelectTarget(tp,s.atkfilter,tp,LOCATION_MZONE,0,1,1,nil)
end
-- ③效果处理：若对象仍表侧关联且攻击力1000以上，先将其攻击力下降1000，成功后将其以外的自己场上全部表侧表示怪兽攻击力上升1000，均持续到回合结束时
function s.atkop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取③效果发动时指定的对象怪兽 tc
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) and tc:IsFaceup() and tc:IsAttackAbove(1000) then
		-- 那只怪兽的攻击力直到回合结束时下降1000
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(-1000)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
		if not tc:IsImmuneToEffect(e) and not tc:IsHasEffect(EFFECT_REVERSE_UPDATE) then
			-- 获取自己主要怪兽区中除对象怪兽 tc 以外的全部表侧表示怪兽组成卡片组 g
			local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,LOCATION_MZONE,0,tc)
			local oc=g:GetFirst()
			while oc do
				-- 那只怪兽以外的自己场上的全部怪兽的攻击力直到回合结束时上升1000
				local e2=Effect.CreateEffect(e:GetHandler())
				e2:SetType(EFFECT_TYPE_SINGLE)
				e2:SetCode(EFFECT_UPDATE_ATTACK)
				e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
				e2:SetValue(1000)
				e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
				oc:RegisterEffect(e2)
				oc=g:GetNext()
			end
		end
	end
end
