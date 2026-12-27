--トリックスター・ディフュージョン
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：可以从以下效果选择1个发动。
-- ●自己墓地的怪兽作为融合素材除外，把1只「淘气仙星」融合怪兽融合召唤。
-- ●进行1只「淘气仙星」连接怪兽的连接召唤。
-- ②：把墓地的这张卡除外，以自己场上1只「淘气仙星」怪兽为对象才能发动。这个回合，只要那只怪兽在自己场上表侧表示存在，对方怪兽只能选择作为对象的怪兽作为攻击对象。
local s,id,o=GetID()
-- 注册①的发动效果（二选一：墓地除外融合召唤或连接召唤）与②的墓地二速效果（除外自身限定对方攻击目标）
function s.initial_effect(c)
	-- 这个卡名的①②的效果1回合各能使用1次。①：可以从以下效果选择1个发动。（注：第12行 EFFECT_FLAG_PLAYER_TARGET 为无实际作用的残留标志，不影响结算）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- 这个卡名的①②的效果1回合各能使用1次。②：把墓地的这张卡除外，以自己场上1只「淘气仙星」怪兽为对象才能发动。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"强制攻击对象"
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetCountLimit(1,id+o)
	-- 设置②效果的发动代价：将墓地的这张卡表侧表示除外
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(s.csbtg)
	e2:SetOperation(s.csbop)
	-- [Warning/YGO400 需核对裁定的空发风险提示] ②为自由连锁的墓地二速效果，仅施加本回合战阶相关的攻击目标限制，脚本未设置 aux.bpcon；虽官方 cid=20296 仅注明「墓地发动且伤害步骤不可发动」、未单列先攻/MP2/EP 裁定，但按 OCG 对纯本回合战斗限制效果的常见空发裁定，当前写法允许在先攻第1回合、跳过战阶回合、主要阶段2与结束阶段空发，建议核对最新裁定后补充 e2:SetCondition(aux.bpcon)（切勿直接用 Duel.IsAbleToEnterBP()，否则按 ocgcore/field.cpp:3673 在战斗阶段内会返回 false）。另注：s.csbop 还存在遗漏 EFFECT_CANNOT_DIRECT_ATTACK 的独立缺陷，见第133行注释。
	c:RegisterEffect(e2)
end
s.fusion_effect=true
-- 融合素材过滤：是怪兽卡、可作为融合素材且可以被除外
function s.filter1(c,tp)
	return c:IsType(TYPE_MONSTER) and c:IsCanBeFusionMaterial() and c:IsAbleToRemove()
end
-- 融合怪兽过滤：是「淘气仙星」字段（0xfb）的融合怪兽、满足额外过滤 f、可以以融合召唤方式特殊召唤，且满足素材组合 m
function s.filter2(c,e,tp,m,f,chkf)
	return c:IsType(TYPE_FUSION) and c:IsSetCard(0xfb) and (not f or f(c))
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false) and c:CheckFusionMaterial(m,nil,chkf)
end
-- 连接怪兽过滤：属于「淘气仙星」字段（0xfb）且当前满足连接召唤条件
function s.filter(c)
	return c:IsLinkSummonable(nil) and c:IsSetCard(0xfb)
end
-- ①效果的发动检查与分支选择：判定能否以墓地素材除外融合召唤或连接召唤「淘气仙星」怪兽，选择分支后将选项存入 Label 并登记对应操作信息
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	local chkf=tp
	-- 获取自己墓地中所有满足 filter1 条件（可除外作融合素材）的怪兽组
	local mg1=Duel.GetMatchingGroup(s.filter1,tp,LOCATION_GRAVE,0,nil,tp)
	-- 检查自己额外卡组是否存在可用墓地素材组 mg1 融合召唤的「淘气仙星」融合怪兽
	local res=Duel.IsExistingMatchingCard(s.filter2,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg1,nil,chkf)
	if not res then
		-- 获取当前自己受到的「连锁素材」类替代融合素材效果
		local ce=Duel.GetChainMaterial(tp)
		if ce~=nil then
			local fgroup=ce:GetTarget()
			local mg2=fgroup(ce,e,tp)
			local mf=ce:GetValue()
			-- 使用替代融合素材效果 ce 提供的素材组 mg2，再次检查能否融合召唤「淘气仙星」融合怪兽
			res=Duel.IsExistingMatchingCard(s.filter2,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg2,mf,chkf)
		end
	end
	if chk==0 then
		-- 发动前确认：至少满足「墓地除外融合召唤」或「连接召唤」两个分支中的1个
		return res or Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_EXTRA,0,1,nil)
	end
	local op=0
	-- 若融合召唤与连接召唤两个分支同时满足条件
	if res and Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_EXTRA,0,1,nil) then
		-- 向自己发送提示「请选择要发动的效果」
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EFFECT)  --"请选择要发动的效果"
		-- 让自己在「融合效果」（op=1）和「连接召唤」（op=2）两个选项中选择1个
		op=Duel.SelectOption(tp,aux.Stringid(id,2),aux.Stringid(id,3))+1  --"融合效果/连接召唤"
	elseif res then
		-- 向自己发送提示「请选择要发动的效果」
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EFFECT)  --"请选择要发动的效果"
		-- 仅融合分支可用时，让玩家确认选择「融合效果」（op=1）
		op=Duel.SelectOption(tp,aux.Stringid(id,2))+1  --"融合效果"
	else
		-- 向自己发送提示「请选择要发动的效果」
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EFFECT)  --"请选择要发动的效果"
		-- 仅连接分支可用时，让玩家确认选择「连接召唤」（op=2）
		op=Duel.SelectOption(tp,aux.Stringid(id,3))+2  --"连接召唤"
	end
	e:SetLabel(op)
	if op==1 then
		e:SetCategory(CATEGORY_REMOVE+CATEGORY_SPECIAL_SUMMON+CATEGORY_FUSION_SUMMON)
		-- 设置操作信息：预告从额外卡组特殊召唤1只怪兽
		Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
		-- 设置操作信息：预告将自己墓地的卡（至少1张）除外
		Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,tp,LOCATION_GRAVE)
	else
		e:SetCategory(CATEGORY_SPECIAL_SUMMON)
		-- 设置操作信息：预告将进行1次特殊召唤（连接召唤）
		Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,0,0)
	end
end
-- ①效果处理：按发动时选择的 op 分支执行墓地除外融合召唤（受王家长眠之谷过滤与连锁素材支持）或直接进行「淘气仙星」连接怪兽的连接召唤
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local op=e:GetLabel()
	if op==1 then
		local chkf=tp
		-- 获取墓地可用融合素材组，并通过 aux.NecroValleyFilter 排除受「王家长眠之谷」等效果影响无法除外的怪兽
		local mg1=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.filter1),tp,LOCATION_GRAVE,0,nil,tp)
		-- 获取额外卡组中可用墓地素材 mg1 融合召唤的「淘气仙星」融合怪兽组
		local sg1=Duel.GetMatchingGroup(s.filter2,tp,LOCATION_EXTRA,0,nil,e,tp,mg1,nil,chkf)
		local mg2=nil
		local sg2=nil
		-- 获取当前自己受到的「连锁素材」类替代融合素材效果
		local ce=Duel.GetChainMaterial(tp)
		if ce~=nil then
			local fgroup=ce:GetTarget()
			mg2=fgroup(ce,e,tp)
			local mf=ce:GetValue()
			-- 获取可用替代素材效果 ce 的素材组 mg2 融合召唤的「淘气仙星」融合怪兽组
			sg2=Duel.GetMatchingGroup(s.filter2,tp,LOCATION_EXTRA,0,nil,e,tp,mg2,mf,chkf)
		end
		if sg1:GetCount()>0 or (sg2~=nil and sg2:GetCount()>0) then
			local sg=sg1:Clone()
			if sg2 then sg:Merge(sg2) end
			-- 向自己发送选卡提示「请选择要特殊召唤的卡」
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
			local tg=sg:Select(tp,1,1,nil)
			local tc=tg:GetFirst()
			-- 判断是否使用常规的墓地除外融合处理（而非替代融合素材效果 ce）
			if sg1:IsContains(tc) and (sg2==nil or not sg2:IsContains(tc) or not Duel.SelectYesNo(tp,ce:GetDescription())) then
				-- 从墓地素材组 mg1 中为融合怪兽 tc 选择融合素材
				local mat1=Duel.SelectFusionMaterial(tp,tc,mg1,nil,chkf)
				tc:SetMaterial(mat1)
				-- 以效果·融合素材原因将所选素材表侧表示除外
				Duel.Remove(mat1,POS_FACEUP,REASON_EFFECT+REASON_MATERIAL+REASON_FUSION)
				-- 中断处理，使「除外素材」与「特殊召唤」视为不同时发生（符合官方 cid=20296 裁定）
				Duel.BreakEffect()
				-- 将所选「淘气仙星」融合怪兽以表侧表示融合召唤到自己场上
				Duel.SpecialSummon(tc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)
			else
				-- 选择替代融合素材效果 ce 的素材组 mg2 来作为 tc 的融合素材
				local mat2=Duel.SelectFusionMaterial(tp,tc,mg2,nil,chkf)
				local fop=ce:GetOperation()
				fop(ce,e,tp,tc,mat2)
			end
			tc:CompleteProcedure()
		end
	elseif op==2 then
		-- 向自己发送选卡提示「请选择要特殊召唤的卡」
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 从额外卡组选择1只满足连接召唤条件的「淘气仙星」连接怪兽
		local g=Duel.SelectMatchingCard(tp,s.filter,tp,LOCATION_EXTRA,0,1,1,nil)
		local tc=g:GetFirst()
		if tc then
			-- 立即进行所选「淘气仙星」连接怪兽的连接召唤（符合官方 cid=20296 裁定）
			Duel.LinkSummon(tp,tc,nil)
		end
	end
end
-- ②效果对象过滤：属于「淘气仙星」字段（0xfb）且为表侧表示
function s.csbfilter(c)
	return c:IsSetCard(0xfb) and c:IsFaceup()
end
-- ②效果取对象与检查：以自己场上1只表侧表示「淘气仙星」怪兽为对象
function s.csbtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and s.csbfilter(chkc) end
	-- 发动前确认：检查自己怪兽区是否存在至少1只表侧表示「淘气仙星」怪兽可作为对象
	if chk==0 then return Duel.IsExistingTarget(s.csbfilter,tp,LOCATION_MZONE,0,1,nil) end
	-- 向自己发送选卡提示「请选择表侧表示的卡」
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 从自己怪兽区选择1只表侧表示「淘气仙星」怪兽作为连锁对象
	local g=Duel.SelectTarget(tp,s.csbfilter,tp,LOCATION_MZONE,0,1,1,nil)
end
-- ②效果处理：若对象怪兽仍与效果有联系且为表侧表示，则在其上注册攻击目标限制效果【真实缺陷：仅注册 EFFECT_CANNOT_SELECT_BATTLE_TARGET，未补充 EFFECT_CANNOT_DIRECT_ATTACK，漏禁直接攻击，违背官方 FAQ 23993】
function s.csbop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取②效果取对象的那只自己场上「淘气仙星」怪兽
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) and tc:IsFaceup() then
		-- 这个回合，只要那只怪兽在自己场上表侧表示存在，对方怪兽只能选择作为对象的怪兽作为攻击对象。【真实缺陷：依据官方 FAQ 23993，本卡「〜しか攻撃対象に選択できない」也会禁止对方直接攻击；但 ocgcore/field.cpp:2485-2499 中 EFFECT_CANNOT_SELECT_BATTLE_TARGET 仅过滤怪兽攻击对象，不阻止 direct_attackable，脚本缺少对直接攻击的限制（EFFECT_CANNOT_DIRECT_ATTACK）】
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_FIELD)
		e1:SetRange(LOCATION_MZONE)
		e1:SetTargetRange(0,LOCATION_MZONE)
		e1:SetCode(EFFECT_CANNOT_SELECT_BATTLE_TARGET)
		e1:SetValue(s.lklimit)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
	end
end
-- 攻击目标限制条件：阻止对方怪兽选择该效果宿主（即对象怪兽）以外的怪兽作为攻击对象
function s.lklimit(e,c)
	return c~=e:GetHandler()
end
