--闇と消滅の竜
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：从额外卡组把1只龙族·8星怪兽除外才能发动。这张卡从手卡特殊召唤。这个回合，自己不是龙族怪兽不能特殊召唤。
-- ②：可以从以下效果选择1个发动。
-- ●自己的手卡·场上的怪兽作为融合素材，把1只融合怪兽融合召唤。
-- ●以场上1只其他的攻击表示怪兽为对象才能发动。这张卡的攻击力·守备力下降500，作为对象的怪兽破坏。
local s,id,o=GetID()
-- 初始化卡片效果：注册①手卡特殊召唤效果 e1（与自身卡名共享 1 回合 1 次，id），以及共用 1 回合 1 次（id+o）的②两个选项起动效果：融合召唤 e2 与降攻守破坏 e3
function s.initial_effect(c)
	-- 这个卡名的①的效果1回合只能使用1次。①：从额外卡组把1只龙族·8星怪兽除外才能发动。这张卡从手卡特殊召唤。这个回合，自己不是龙族怪兽不能特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"手卡特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.spcost)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- 这个卡名的②的效果1回合只能使用1次。②：可以从以下效果选择1个发动。●自己的手卡·场上的怪兽作为融合素材，把1只融合怪兽融合召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"融合召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_FUSION_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetHintTiming(0,TIMING_MAIN_END)
	e2:SetCountLimit(1,id+o)
	e2:SetTarget(s.ftg)
	e2:SetOperation(s.fop)
	c:RegisterEffect(e2)
	-- 这个卡名的②的效果1回合只能使用1次。②：可以从以下效果选择1个发动。●以场上1只其他的攻击表示怪兽为对象才能发动。这张卡的攻击力·守备力下降500，作为对象的怪兽破坏。（注意 atkop 第150行 e1 缺 RESET_DISABLE 且被 e2 Clone，属真实缺陷）
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))  --"怪兽破坏"
	e3:SetCategory(CATEGORY_ATKCHANGE+CATEGORY_DESTROY)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,id+o)
	e3:SetTarget(s.atktg)
	e3:SetOperation(s.atkop)
	c:RegisterEffect(e3)
end
s.fusion_effect=true
-- ①效果的代价过滤函数：检查卡片是否为龙族、8 星且可以作为代价除外
function s.costfilter(c)
	return c:IsRace(RACE_DRAGON) and c:IsLevel(8) and c:IsAbleToRemoveAsCost()
end
-- ①效果的代价函数：检查并从自己额外卡组选择 1 只龙族·8 星怪兽表侧除外作为发动代价
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 发动前检查自己额外卡组中是否存在至少 1 只满足 costfilter 的龙族·8 星怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_EXTRA,0,1,nil) end
	-- 向玩家发送“请选择要除外的卡”的界面提示
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让玩家从自己额外卡组中选择 1 只龙族·8 星怪兽
	local g=Duel.SelectMatchingCard(tp,s.costfilter,tp,LOCATION_EXTRA,0,1,1,nil)
	-- 以代价原因（REASON_COST）将所选怪兽表侧表示除外
	Duel.Remove(g,POS_FACEUP,REASON_COST)
end
-- ①效果的目标检查与操作信息：检查自己怪兽区有空位且本卡可从手卡正常特殊召唤，设置操作信息
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 在发动前确认自己主要怪兽区至少有 1 个可用空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 设置当前连锁的操作信息：将从手卡特殊召唤本卡 1 只
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- ①效果的处理函数：若本卡仍与本效果有联系则从手卡表侧特殊召唤，并在本回合内施加非龙族怪兽不能特殊召唤的玩家限制（即使未特召成功也适用）
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	if e:GetHandler():IsRelateToEffect(e) then
		-- 将本卡在自己场上表侧表示特殊召唤
		Duel.SpecialSummon(e:GetHandler(),0,tp,tp,false,false,POS_FACEUP)
	end
	-- 这个回合，自己不是龙族怪兽不能特殊召唤。（该限制在 spop 中注册至回合结束时生效；本行片段同时横跨后续②效果相关辅助函数定义）
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetTargetRange(1,0)
	e1:SetTarget(s.spelimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 将非龙族特召限制效果 e1 注册到自己玩家的场地
	Duel.RegisterEffect(e1,tp)
end
-- ①效果后续限制的判定函数：拦截非龙族（not IsRace(RACE_DRAGON)）的特殊召唤
function s.spelimit(e,c)
	return not c:IsRace(RACE_DRAGON)
end
-- ②融合选项的素材过滤函数：排除不受当前融合效果影响的怪兽
function s.filter1(c,e)
	return not c:IsImmuneToEffect(e)
end
-- ②融合选项的融合怪兽过滤函数：检查卡片为融合怪兽、满足连锁素材额外限定（若有）、可按融合方式特殊召唤且能以当前素材组满足融合素材条件
function s.filter2(c,e,tp,m,f,chkf)
	return c:IsType(TYPE_FUSION) and (not f or f(c))
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false) and c:CheckFusionMaterial(m,nil,chkf)
end
-- ②融合选项的目标检查：确认存在可用手卡·场上融合素材（或连锁素材效果提供素材）能融合召唤至少 1 只额外卡组融合怪兽，并设置特殊召唤操作信息
function s.ftg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local chkf=tp
		-- 获取自己可用的融合素材卡片组（默认包含手卡与场上怪兽及额外融合素材效果赋予的卡）
		local mg1=Duel.GetFusionMaterial(tp)
		-- 检查额外卡组是否存在可用融合素材组 mg1 融合召唤的融合怪兽
		local res=Duel.IsExistingMatchingCard(s.filter2,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg1,nil,chkf)
		if not res then
			-- 检查当前玩家是否受到「连锁素材」类效果的影响
			local ce=Duel.GetChainMaterial(tp)
			if ce~=nil then
				local fgroup=ce:GetTarget()
				local mg2=fgroup(ce,e,tp)
				local mf=ce:GetValue()
				-- 使用连锁素材效果提供的素材组 mg2 与限定函数 mf 重新检查是否存在可融合召唤的怪兽
				res=Duel.IsExistingMatchingCard(s.filter2,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg2,mf,chkf)
			end
		end
		return res
	end
	-- 设置当前连锁的操作信息：预计从自己额外卡组特殊召唤 1 只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
-- ②融合选项的处理函数：重新筛选免疫后融合素材与连锁素材，让玩家选择 1 只融合怪兽，按普通融合（素材送墓后 BreakEffect 再融合特召）或连锁素材效果处理并完成融合召唤手续
function s.fop(e,tp,eg,ep,ev,re,r,rp)
	local chkf=tp
	-- 获取自己当前可用融合素材并过滤掉不受本效果影响的怪兽
	local mg1=Duel.GetFusionMaterial(tp):Filter(s.filter1,nil,e)
	-- 获取额外卡组中可用 mg1 融合召唤的融合怪兽组
	local sg1=Duel.GetMatchingGroup(s.filter2,tp,LOCATION_EXTRA,0,nil,e,tp,mg1,nil,chkf)
	local mg2=nil
	local sg2=nil
	-- 检查当前玩家是否受到「连锁素材」类效果的影响
	local ce=Duel.GetChainMaterial(tp)
	if ce~=nil then
		local fgroup=ce:GetTarget()
		mg2=fgroup(ce,e,tp)
		local mf=ce:GetValue()
		-- 获取额外卡组中可用连锁素材 mg2 及限定 mf 融合召唤的融合怪兽组
		sg2=Duel.GetMatchingGroup(s.filter2,tp,LOCATION_EXTRA,0,nil,e,tp,mg2,mf,chkf)
	end
	if #sg1>0 or (sg2~=nil and #sg2>0) then
		local sg=sg1:Clone()
		if sg2 then sg:Merge(sg2) end
		-- 向玩家发送“请选择要特殊召唤的卡”的界面提示
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		local tg=sg:Select(tp,1,1,nil)
		local tc=tg:GetFirst()
		-- 判定选中的融合怪兽是否走普通融合分支（在 sg1 中，且不在 sg2 中或玩家选择不使用连锁素材效果）
		if sg1:IsContains(tc) and (sg2==nil or not sg2:IsContains(tc) or not Duel.SelectYesNo(tp,ce:GetDescription())) then
			-- 让玩家从 mg1 中为目标融合怪兽选择一组合法融合素材
			local mat1=Duel.SelectFusionMaterial(tp,tc,mg1,nil,chkf)
			tc:SetMaterial(mat1)
			-- 以效果、素材、融合原因将所选融合素材送去墓地
			Duel.SendtoGrave(mat1,REASON_EFFECT+REASON_MATERIAL+REASON_FUSION)
			-- 中断当前效果（使送墓与之后的融合特殊召唤视为不同时处理，会影响时点判定）
			Duel.BreakEffect()
			-- 以融合召唤方式将所选融合怪兽在自己场上表侧表示特殊召唤
			Duel.SpecialSummon(tc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)
		else
			-- 在连锁素材分支中，让玩家从 mg2 中选择融合素材
			local mat2=Duel.SelectFusionMaterial(tp,tc,mg2,nil,chkf)
			local fop=ce:GetOperation()
			fop(ce,e,tp,tc,mat2)
		end
		tc:CompleteProcedure()
	end
end
-- ②破坏选项的目标过滤函数：要求卡片为表侧表示且处于攻击表示
function s.atkfilter(c)
	return c:IsFaceup() and c:IsPosition(POS_ATTACK)
end
-- ②破坏选项的目标检查与选择：确认本卡当前攻守均在 500 以上且场上存在其他攻击表示怪兽，让玩家选 1 只作为对象并设置破坏操作信息
function s.atktg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc~=c and s.atkfilter(chkc) end
	-- 在发动前确认本卡攻击力和守备力均不低于 500，且场上存在其他可成为对象的表侧攻击表示怪兽
	if chk==0 then return c:IsAttackAbove(500) and c:IsDefenseAbove(500) and Duel.IsExistingTarget(s.atkfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,c) end
	-- 向玩家发送“请选择表侧表示的卡”的界面提示
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让玩家从双方怪兽区中选择 1 只除本卡外的攻击表示怪兽设为当前连锁的对象
	local tc=Duel.SelectTarget(tp,s.atkfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,c)
	-- 设置当前连锁的操作信息：预计破坏所选中的对象怪兽 1 只
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,tc,1,0,0)
end
-- ②破坏选项的处理函数：若本卡仍表侧表示、与效果有联系且攻守均在 500 以上，则下降自身攻守各 500，若未受反转变更影响且对象仍合法则将其破坏（注意第150行 e1 缺 RESET_DISABLE 且被 e2 克隆继承，属真实缺陷）
function s.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁指定的目标怪兽
	local tc=Duel.GetFirstTarget()
	if c:IsRelateToEffect(e) and c:IsFaceup() and c:IsAttackAbove(500) and c:IsDefenseAbove(500) then
		-- 这张卡的攻击力·守备力下降500。（给自身注册降攻守单卡效果；注意第150行 e1 缺 RESET_DISABLE 且被 e2 Clone，属真实缺陷）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(-500)
		-- [真实缺陷/YGO401] 仅作用于自身的攻守变化效果未在 SetReset 中包含 RESET_DISABLE（且第152行 e2=e1:Clone() 一并继承该缺失）；官方 FAQ 明示「このカードの効果が無効化された場合に、『攻撃力・守備力を５００ダウン』する効果の適用はなくなります」，且按 FAQ 18191 与 ocgcore card.cpp:1750 / effect.cpp:635-638，缺失 RESET_DISABLE 会导致无限泡影/效果遮蒙者等临时无效结束后下降的 500 攻守错误回弹。应改为 RESET_EVENT+RESETS_STANDARD+RESET_DISABLE
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		c:RegisterEffect(e1)
		local e2=e1:Clone()
		e2:SetCode(EFFECT_UPDATE_DEFENSE)
		c:RegisterEffect(e2)
		if not c:IsHasEffect(EFFECT_REVERSE_UPDATE) and tc:IsType(TYPE_MONSTER) and tc:IsRelateToEffect(e) then
			-- 以效果破坏原因（REASON_EFFECT）破坏作为对象的怪兽
			Duel.Destroy(tc,REASON_EFFECT)
		end
	end
end
