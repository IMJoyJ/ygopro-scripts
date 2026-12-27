--パーティカル・フュージョン
-- 效果：
-- 从自己场上把融合怪兽卡决定的融合素材怪兽送去墓地，把名字带有「宝石骑士」的那1只融合怪兽当作融合召唤从额外卡组特殊召唤。这个效果融合召唤成功时，把墓地存在的这张卡从游戏中除外，选择那次融合召唤使用的1只名字带有「宝石骑士」的融合素材怪兽发动。那只融合怪兽的攻击力直到结束阶段时上升选择的怪兽的攻击力数值。
function c39261576.initial_effect(c)
	-- 从自己场上把融合怪兽卡决定的融合素材怪兽送去墓地，把名字带有「宝石骑士」的那1只融合怪兽当作融合召唤从额外卡组特殊召唤
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_FUSION_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(c39261576.target)
	e1:SetOperation(c39261576.activate)
	c:RegisterEffect(e1)
	-- 这个效果融合召唤成功时，把墓地存在的这张卡从游戏中除外，选择那次融合召唤使用的1只名字带有「宝石骑士」的融合素材怪兽发动。那只融合怪兽的攻击力直到结束阶段时上升选择的怪兽的攻击力数值
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_ATKCHANGE)
	e2:SetDescription(aux.Stringid(39261576,0))  --"攻击上升"
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCode(EVENT_CUSTOM+39261576)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCondition(c39261576.atkcon)
	e2:SetCost(c39261576.atkcost)
	e2:SetTarget(c39261576.atktg)
	e2:SetOperation(c39261576.atkop)
	e2:SetLabelObject(e1)
	c:RegisterEffect(e2)
end
-- 己方融合素材筛选函数：在场上且不免疫本效果的卡
function c39261576.filter1(c,e)
	return c:IsOnField() and not c:IsImmuneToEffect(e)
end
-- 融合怪兽筛选函数：融合怪兽、属于「宝石骑士」字段（0x1047）、满足额外限制函数 f、能被融合召唤且素材组 m 中存在合法素材组合
function c39261576.filter2(c,e,tp,m,f,chkf)
	return c:IsType(TYPE_FUSION) and c:IsSetCard(0x1047) and (not f or f(c))
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false) and c:CheckFusionMaterial(m,nil,chkf)
end
-- e1的Target回调：检查己方场上素材（及连锁素材等替代效果）是否能融合召唤「宝石骑士」融合怪兽，并设置从额外卡组特殊召唤的操作信息
function c39261576.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local chkf=tp
		-- 获取己方可用的融合素材并筛选出位于场上的卡
		local mg1=Duel.GetFusionMaterial(tp):Filter(Card.IsOnField,nil)
		-- 检查己方额外卡组是否存在至少1只可用 mg1 融合召唤的「宝石骑士」融合怪兽
		local res=Duel.IsExistingMatchingCard(c39261576.filter2,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg1,nil,chkf)
		if not res then
			-- 检查己方是否受到连锁素材等（EFFECT_CHAIN_MATERIAL）替代融合素材的效果影响
			local ce=Duel.GetChainMaterial(tp)
			if ce~=nil then
				local fgroup=ce:GetTarget()
				local mg2=fgroup(ce,e,tp)
				local mf=ce:GetValue()
				-- 若存在连锁素材效果，再检查使用其提供的素材 mg2 是否能融合召唤「宝石骑士」融合怪兽
				res=Duel.IsExistingMatchingCard(c39261576.filter2,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg2,mf,chkf)
			end
		end
		return res
	end
	-- 设置操作信息：预计从己方额外卡组特殊召唤1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
-- e1的Operation回调：从常规场上素材或连锁素材效果中选择融合召唤1只「宝石骑士」融合怪兽，并注册在连锁串结束时触发自定义事件以便后续发动墓地效果
function c39261576.activate(e,tp,eg,ep,ev,re,r,rp)
	local chkf=tp
	-- 获取己方可用的融合素材并筛选出位于场上且不免疫本效果的卡
	local mg1=Duel.GetFusionMaterial(tp):Filter(c39261576.filter1,nil,e)
	-- 获取己方额外卡组当前可用 mg1 融合召唤的「宝石骑士」融合怪兽组
	local sg1=Duel.GetMatchingGroup(c39261576.filter2,tp,LOCATION_EXTRA,0,nil,e,tp,mg1,nil,chkf)
	local mg2=nil
	local sg2=nil
	-- 获取己方当前受到的连锁素材效果（若无则为 nil）
	local ce=Duel.GetChainMaterial(tp)
	if ce~=nil then
		local fgroup=ce:GetTarget()
		mg2=fgroup(ce,e,tp)
		local mf=ce:GetValue()
		-- 若存在连锁素材效果，获取其提供的素材下可融合召唤的「宝石骑士」融合怪兽组
		sg2=Duel.GetMatchingGroup(c39261576.filter2,tp,LOCATION_EXTRA,0,nil,e,tp,mg2,mf,chkf)
	end
	if sg1:GetCount()>0 or (sg2~=nil and sg2:GetCount()>0) then
		local sg=sg1:Clone()
		if sg2 then sg:Merge(sg2) end
		-- 向己方玩家发送选择提示信息：“请选择要特殊召唤的卡”
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		local tg=sg:Select(tp,1,1,nil)
		local tc=tg:GetFirst()
		-- 判断所选融合怪兽是否采用常规场上素材路径（不在连锁素材候选内，或玩家选择不使用连锁素材）
		if sg1:IsContains(tc) and (sg2==nil or not sg2:IsContains(tc) or not Duel.SelectYesNo(tp,ce:GetDescription())) then
			-- 让己方从常规场上素材 mg1 中为目标融合怪兽选择合法融合素材
			local mat1=Duel.SelectFusionMaterial(tp,tc,mg1,nil,chkf)
			tc:SetMaterial(mat1)
			-- 以效果·融合素材原因将所选素材怪兽送去墓地
			Duel.SendtoGrave(mat1,REASON_EFFECT+REASON_MATERIAL+REASON_FUSION)
			-- 中断当前处理，使送墓素材与后续融合召唤视为不同时处理
			Duel.BreakEffect()
			-- 将目标融合怪兽以融合召唤方式表侧表示特殊召唤到己方场上
			Duel.SpecialSummon(tc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)
			e:SetLabelObject(tc)
		else
			-- 当走连锁素材分支时，让己方从 mg2 中选择融合素材
			local mat2=Duel.SelectFusionMaterial(tp,tc,mg2,nil,chkf)
			local fop=ce:GetOperation()
			fop(ce,e,tp,tc,mat2)
			e:SetLabelObject(tc)
		end
		tc:CompleteProcedure()
		-- 注册在当前连锁串结束时抛出 EVENT_CUSTOM+39261576 的临时效果，用于衔接②效果：把墓地这张卡除外并选择1只「宝石骑士」素材使融合怪兽攻击力直到结束阶段上升其攻击力
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e1:SetCode(EVENT_CHAIN_END)
		e1:SetOperation(c39261576.evop)
		e1:SetLabelObject(e)
		-- 为己方注册该一次性连锁串结束时触发的临时永续效果
		Duel.RegisterEffect(e1,tp)
	end
end
-- e2的Condition回调：仅当自定义事件的触发原因效果 re 就是本卡①效果（e1）时才满足发动条件
function c39261576.atkcon(e,tp,eg,ep,ev,re,r,rp)
	return re==e:GetLabelObject()
end
-- e2的Cost回调：检查本卡能否除外，并在发动时将墓地的本卡表侧表示除外作为代价
function c39261576.atkcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 【确认真实脚本缺陷 YGO352】此处 Cost 回调以 REASON_COST 执行 Duel.Remove，但校验使用了非代价谓词 IsAbleToRemove()，未改用 IsAbleToRemoveAsCost()；在涉及代价除外限制/特殊状态（如禁止作为代价除外、灵摆/衍生物等）时判定与实际代价支付可能不一致，正确写法应为 e:GetHandler():IsAbleToRemoveAsCost()
	if chk==0 then return e:GetHandler():IsAbleToRemove() end
	-- 将墓地的本卡以表侧表示、代价原因（REASON_COST）从游戏中除外
	Duel.Remove(e:GetHandler(),POS_FACEUP,REASON_COST)
end
-- e2的Target回调：从被融合召唤怪兽的融合素材中检查并选择1只「宝石骑士」怪兽作为对象，同时让融合怪兽与本效果建立联系
function c39261576.atktg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local tc=eg:GetFirst()
	local mat=tc:GetMaterial()
	if chkc then return chkc:IsSetCard(0x1047) and mat:IsContains(chkc) end
	if chk==0 then return mat:IsExists(Card.IsSetCard,1,nil,0x1047) end
	-- 向己方玩家发送选择提示信息：“请选择一个使用的融合素材”
	Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(39261576,1))  --"请选择一个使用的融合素材"
	local g=mat:FilterSelect(tp,Card.IsSetCard,1,1,nil,0x1047)
	tc:CreateEffectRelation(e)
	-- 将选中的「宝石骑士」融合素材卡片组设为当前连锁的对象
	Duel.SetTargetCard(g)
end
-- e2的Operation回调：确认融合怪兽与对象素材仍与本效果有联系后，使融合怪兽攻击力直到结束阶段上升该素材的攻击力数值
function c39261576.atkop(e,tp,eg,ep,ev,re,r,rp)
	local sc=eg:GetFirst()
	if not sc:IsRelateToEffect(e) or sc:IsFacedown() then return end
	-- 获取当前连锁指定的第1个对象卡（所选的「宝石骑士」融合素材）
	local tc=Duel.GetFirstTarget()
	if not tc:IsRelateToEffect(e) then return end
	-- 那只融合怪兽的攻击力直到结束阶段时上升选择的怪兽的攻击力数值
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetValue(tc:GetAttack())
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
	sc:RegisterEffect(e1)
end
-- 临时效果的Operation回调：在连锁串结束时以融合怪兽为事件卡抛出 EVENT_CUSTOM+39261576，清空 LabelObject 并销毁自身
function c39261576.evop(e,tp,eg,ep,ev,re,r,rp)
	local te=e:GetLabelObject()
	local tc=te:GetLabelObject()
	-- 以本次融合召唤的怪兽 tc 和原效果 te 抛出自定义事件 EVENT_CUSTOM+39261576，触发墓地②效果
	Duel.RaiseEvent(tc,EVENT_CUSTOM+39261576,te,0,tp,tp,0)
	te:SetLabelObject(nil)
	e:Reset()
end
