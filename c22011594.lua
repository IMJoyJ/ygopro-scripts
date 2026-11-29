--竜魔導の降霊師
local s,id,o=GetID()
-- 初始化卡片效果：设置苏生限制与连接召唤手续，并注册①起动效果。
function s.initial_effect(c)
	c:EnableReviveLimit()
	-- 设置连接召唤条件：需要效果怪兽2只作为连接素材。
	aux.AddLinkProcedure(c,aux.FilterBoolFunction(Card.IsLinkType,TYPE_EFFECT),2)
	-- ①：把额外卡组1只融合怪兽给对方观看才能发动。从自己墓地选有那只怪兽记述卡名的1只融合怪兽以外的怪兽（与这张卡卡名不同），直到结束阶段这张卡当作和那只怪兽同名卡使用。那之后，可以把自己的手卡·场上·墓地的怪兽作为融合素材除外，把给对方观看的那只融合怪兽融合召唤。这个效果的发动后，直到回合结束时自己不是融合怪兽不能从额外卡组特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_FUSION_SUMMON+CATEGORY_SPECIAL_SUMMON+CATEGORY_GRAVE_ACTION+CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.codetg)
	e1:SetOperation(s.codeop)
	c:RegisterEffect(e1)
end
-- 过滤条件：筛选额外卡组中、且自己墓地存在符合条件的记述怪兽的融合怪兽。
function s.filter1(c,tp,ec)
	-- 判断卡是否为融合怪兽，且自己墓地存在至少1只满足条件的关联怪兽。
	return c:IsType(TYPE_FUSION) and Duel.IsExistingMatchingCard(s.filter2,tp,LOCATION_GRAVE,0,1,nil,c,ec)
end
-- 过滤条件：筛选融合怪兽文本上记述其卡名、非融合怪兽且卡名与当前连接怪兽不同的墓地怪兽。
function s.filter2(c,fc,ec)
	-- 检查该卡名是否记述在目标融合怪兽文本中，且自身为融合怪兽以外的怪兽。
	return aux.IsCodeListed(fc,c:GetCode()) and not c:IsType(TYPE_FUSION) and c:IsType(TYPE_MONSTER)
		and not c:IsCode(ec:GetCode())
end
-- ①效果的目标检查：确认额外卡组存在可作为展示对象的融合怪兽。
function s.codetg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查：判断额外卡组是否存在至少1只满足条件的融合怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(s.filter1,tp,LOCATION_EXTRA,0,1,nil,tp,e:GetHandler()) end
end
-- 融合素材过滤条件：筛选可除外且不受此效果影响的手卡·场上素材卡。
function s.mfilter1(c,e)
	return c:IsAbleToRemove() and not c:IsImmuneToEffect(e)
end
-- 墓地融合素材过滤条件：筛选可作为融合素材除外的墓地怪兽。
function s.mfilter2(c,e)
	return c:IsAbleToRemove() and c:IsType(TYPE_MONSTER)
end
-- 为玩家注册直到回合结束时为止的额外卡组特殊召唤自肃效果。
function s.regeff(e,tp)
	-- 这个效果的发动后，直到回合结束时自己不是融合怪兽不能从额外卡组特殊召唤；处理时把额外卡组1只融合怪兽给对方观看，并从自己墓地选1只对应怪兽。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetTargetRange(1,0)
	e1:SetTarget(s.splimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 将额外卡组特殊召唤限制效果注册给效果发动玩家。
	Duel.RegisterEffect(e1,tp)
end
-- ①效果的处理过程：展示额外卡组1只融合怪兽，选墓地对应怪兽让自身直到结束阶段变为同名，之后可除外手卡·场上·墓地素材将其融合召唤，并施加额外卡组融合自肃。
function s.codeop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsFacedown() or not c:IsRelateToChain() then
		s.regeff(e,tp)
		return
	end
	-- 向自己发送选择提示：请选择给对方确认的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)  --"请选择给对方确认的卡"
	-- 让玩家从额外卡组选择1只满足条件的融合怪兽作为展示卡。
	local cg=Duel.SelectMatchingCard(tp,s.filter1,tp,LOCATION_EXTRA,0,1,1,nil,tp,c)
	if cg:GetCount()==0 then
		s.regeff(e,tp)
		return
	end
	-- 将选中的融合怪兽向对方玩家公开确认。
	Duel.ConfirmCards(1-tp,cg)
	local fc=cg:GetFirst()
	-- 向自己发送选择提示：请选择效果的对象。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 让玩家从墓地选择1只被该融合怪兽记述卡名且满足条件的怪兽。
	local g=Duel.SelectMatchingCard(tp,s.filter2,tp,LOCATION_GRAVE,0,1,1,nil,fc,c)
	local tc=g:GetFirst()
	if tc then
		-- 对选中的墓地怪兽显示被选择的动画提示。
		Duel.HintSelection(g)
		-- 直到结束阶段，这张卡当作与那只墓地怪兽相同的卡名使用。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetCode(EFFECT_CHANGE_CODE)
		e1:SetValue(tc:GetCode())
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		c:RegisterEffect(e1)
		-- 注册在结束阶段触发的连续效果，用于在回合结束时重置卡名变化并提示对方。
		local e2=Effect.CreateEffect(c)
		e2:SetDescription(aux.Stringid(id,2))
		e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e2:SetCode(EVENT_PHASE+PHASE_END)
		e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
		e2:SetCountLimit(1)
		e2:SetRange(LOCATION_MZONE)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		e2:SetLabelObject(e1)
		e2:SetOperation(s.rstop)
		c:RegisterEffect(e2)
		-- 立刻刷新当前场地与卡片信息，使卡名变更立即反映到后续融合召唤判定中。
		Duel.AdjustAll()
		local chkf=tp
		-- 获取玩家可用作融合素材的手卡·场上怪兽，并过滤掉不受此效果影响的卡。
		local mg1=Duel.GetFusionMaterial(tp):Filter(s.mfilter1,nil,e)
		-- 获取自己墓地不受「王家长眠之谷」影响且可除外的怪兽作为备选融合素材。
		local mg2=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.mfilter2),tp,LOCATION_GRAVE,0,nil)
		mg1:Merge(mg2)
		local res1=fc:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false) and fc:CheckFusionMaterial(mg1,nil,chkf)
		local mg3=nil
		local res2=false
		-- 获取当前对玩家生效的连锁融合素材效果。
		local ce=Duel.GetChainMaterial(tp)
		if ce~=nil then
			local fgroup=ce:GetTarget()
			mg3=fgroup(ce,e,tp)
			local mf=ce:GetValue()
			res2=fc:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false) and mf(fc) and fc:CheckFusionMaterial(mg3,nil,chkf)
		end
		-- 若所展示的融合怪兽可以完成融合召唤，询问玩家是否执行融合召唤。
		if (res1 or res2) and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then
			-- 插入效果处理分隔，使融合召唤与前面的改名处理视为不同时处理。
			Duel.BreakEffect()
			-- 判断是否使用常规融合素材路径（非连锁素材路径或玩家不选择使用连锁素材）。
			if res1 and (not res2 or ce and not Duel.SelectYesNo(tp,ce:GetDescription())) then
				-- 让玩家从常规及墓地融合素材群中为该融合怪兽选择所需素材。
				local mat1=Duel.SelectFusionMaterial(tp,fc,mg1,nil,chkf)
				fc:SetMaterial(mat1)
				-- 将选中的融合素材以表侧表示除外，作为融合召唤的素材。
				Duel.Remove(mat1,POS_FACEUP,REASON_EFFECT+REASON_MATERIAL+REASON_FUSION)
				-- 插入效果处理分隔，使融合召唤与素材除外视为不同时处理。
				Duel.BreakEffect()
				-- 将展示的融合怪兽以融合召唤方式表侧表示特殊召唤到自己场上。
				Duel.SpecialSummon(fc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)
			elseif ce then
				-- 若走连锁素材路径，让玩家从连锁素材群中为该融合怪兽选择融合素材。
				local mat2=Duel.SelectFusionMaterial(tp,fc,mg3,nil,chkf)
				local fop=ce:GetOperation()
				fop(ce,e,tp,fc,mat2)
			end
			fc:CompleteProcedure()
		end
	end
	s.regeff(e,tp)
end
-- 结束阶段触发的卡名还原处理：重置之前赋予的卡名变更效果并向对方提示。
function s.rstop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local e1=e:GetLabelObject()
	e1:Reset()
	-- 对自身显示选定动画提示，表明卡名变更效果已结束。
	Duel.HintSelection(Group.FromCards(c))
	-- 向对方发送提示信息，说明卡名变更效果已结束重置。
	Duel.Hint(HINT_OPSELECTED,1-tp,e:GetDescription())
end
-- 额外卡组特殊召唤限制函数：限制从额外卡组特殊召唤融合怪兽以外的怪兽。
function s.splimit(e,c)
	return not c:IsType(TYPE_FUSION) and c:IsLocation(LOCATION_EXTRA)
end
