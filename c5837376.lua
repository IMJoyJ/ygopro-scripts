--白鴉の魔女の光彩
-- 效果：
-- 这个卡名的①的效果1回合只能使用1次。
-- ①：可以从以下效果选择1个发动。
-- ●从自己的手卡·墓地把1只「白鸦」怪兽特殊召唤。
-- ●从自己的手卡·额外卡组·场上各把最多1只「白鸦」怪兽作为融合素材，把1只「迪亚贝尔」融合怪兽融合召唤。
-- ●自己场上有「迪亚贝尔」怪兽存在的场合，以场上1张表侧表示卡为对象才能发动。那张卡的效果直到回合结束时无效。
local s,id,o=GetID()
-- 卡片初始化函数：注册永续陷阱的卡片发动效果以及①的三选一诱发即时效果
function s.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- 这个卡名的①的效果1回合只能使用1次。①：可以从以下效果选择1个发动。 ●从自己的手卡·墓地把1只「白鸦」怪兽特殊召唤。 ●从自己的手卡·额外卡组·场上各把最多1只「白鸦」怪兽作为融合素材，把1只「迪亚贝尔」融合怪兽融合召唤。 ●自己场上有「迪亚贝尔」怪兽存在的场合，以场上1张表侧表示卡为对象才能发动。那张卡的效果直到回合结束时无效。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))  --"发动效果"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_FUSION_SUMMON+CATEGORY_DISABLE)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_SZONE)
	e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_FUSION_SUMMON)
	e2:SetCountLimit(1,id)
	e2:SetTarget(s.efftg)
	e2:SetOperation(s.effop)
	c:RegisterEffect(e2)
end
-- 过滤函数：判断卡片是否为可被特殊召唤的「白鸦」怪兽
function s.spfilter(c,e,tp)
	return c:IsSetCard(0x1f1) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 过滤函数：判断手卡·场上的卡片是否为不受此效果免疫的「白鸦」怪兽
function s.mfilter1(c,e)
	return c:IsSetCard(0x1f1) and c:IsType(TYPE_MONSTER)
		and not c:IsImmuneToEffect(e)
end
-- 过滤函数：判断额外卡组的卡片是否为可作为融合素材送去墓地的「白鸦」怪兽
function s.mfilter2(c)
	return c:IsSetCard(0x1f1) and c:IsType(TYPE_MONSTER) and c:IsCanBeFusionMaterial() and c:IsAbleToGrave()
end
-- 过滤函数：判断卡片是否为能够以给定素材组进行融合召唤的「迪亚贝尔」融合怪兽
function s.fspfilter(c,e,tp,m,f,chkf)
	return c:IsType(TYPE_FUSION) and c:IsSetCard(0x19b) and (not f or f(c))
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false) and c:CheckFusionMaterial(m,nil,chkf)
end
-- 融合素材额外检查函数：限制所选融合素材中手卡、额外卡组、场上各最多只能包含1只
function s.fcheck(tp,sg,fc)
	return sg:FilterCount(Card.IsLocation,nil,LOCATION_HAND)<=1
		and sg:FilterCount(Card.IsLocation,nil,LOCATION_EXTRA)<=1
		and sg:FilterCount(Card.IsLocation,nil,LOCATION_ONFIELD)<=1
end
-- 素材组检查函数：限制所选融合素材中手卡、额外卡组、场上各最多只能包含1只
function s.gcheck(sg)
	return sg:FilterCount(Card.IsLocation,nil,LOCATION_HAND)<=1
		and sg:FilterCount(Card.IsLocation,nil,LOCATION_EXTRA)<=1
		and sg:FilterCount(Card.IsLocation,nil,LOCATION_ONFIELD)<=1
end
-- 过滤函数：判断卡片是否为自己场上表侧表示的「迪亚贝尔」怪兽
function s.cfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x19b)
end
-- ①效果的发动检查与分支选择：检测三个选项各自是否合法，让控制者选择其中1项并在需要时选取对象及设置效果信息
function s.efftg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 重新验证第三项分支的对象：确认该目标仍在场上且为可被无效的表侧表示卡
	if chkc then return chkc:IsOnField() and aux.NegateAnyFilter(chkc) end
	-- 第一项分支条件检测：确认自己主要怪兽区至少有1个空位
	local res1=Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 第一项分支条件检测：确认自己手卡或墓地中存在可特殊召唤的「白鸦」怪兽
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_HAND+LOCATION_GRAVE,0,1,nil,e,tp)
	local chkf=tp
	-- 获取自己手卡·场上可用于融合且不受此效果免疫的「白鸦」怪兽
	local mg1=Duel.GetFusionMaterial(tp):Filter(s.mfilter1,nil,e)
	-- 获取自己额外卡组中可作为融合素材送去墓地的「白鸦」怪兽
	local mg2=Duel.GetMatchingGroup(s.mfilter2,tp,LOCATION_EXTRA,0,nil)
	mg1:Merge(mg2)
	-- 挂载融合素材区域数量上限的附加检查函数
	aux.FCheckAdditional=s.fcheck
	-- 挂载辅助素材组区域数量上限的检查函数
	aux.GCheckAdditional=s.gcheck
	-- 第二项分支条件检测：确认额外卡组是否存在可用上述素材融合召唤的「迪亚贝尔」融合怪兽
	local res2=Duel.IsExistingMatchingCard(s.fspfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg1,nil,chkf)
	-- 清除融合素材附加检查函数
	aux.FCheckAdditional=nil
	-- 清除辅助素材组附加检查函数
	aux.GCheckAdditional=nil
	if not res2 then
		-- 检查自己是否受到类似「连锁素材」的替代融合素材效果影响
		local ce=Duel.GetChainMaterial(tp)
		if ce~=nil then
			local fgroup=ce:GetTarget()
			local mg3=fgroup(ce,e,tp)
			local mf=ce:GetValue()
			-- 若受连锁素材等效果影响，检测是否存在可用替代素材融合召唤的「迪亚贝尔」融合怪兽
			res2=Duel.IsExistingMatchingCard(s.fspfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg3,mf,chkf)
		end
	end
	-- 第三项分支条件检测：确认自己场上存在表侧表示的「迪亚贝尔」怪兽
	local res3=Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_MZONE,0,1,nil)
		-- 第三项分支条件检测：确认双方场上存在至少1张可被无效的表侧表示卡作为对象
		and Duel.IsExistingTarget(aux.NegateAnyFilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil)
	if chk==0 then return res1 or res2 or res3 end
	-- 让控制者从当前满足发动条件的效果选项中选择1个发动
	local op=aux.SelectFromOptions(tp,
			{res1,aux.Stringid(id,1),1},  --"特殊召唤"
			{res2,aux.Stringid(id,2),2},  --"融合召唤"
			{res3,aux.Stringid(id,3),3})  --"效果无效"
	e:SetLabel(op)
	if op==1 then
		e:SetCategory(CATEGORY_SPECIAL_SUMMON)
		e:SetProperty(EFFECT_FLAG_FUSION_SUMMON)
		-- 为第一项分支设置操作信息：宣告将从自己手卡·墓地特殊召唤1只怪兽
		Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+LOCATION_GRAVE)
	elseif op==2 then
		e:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_FUSION_SUMMON)
		e:SetProperty(EFFECT_FLAG_FUSION_SUMMON)
		-- 为第二项分支设置操作信息：宣告将从额外卡组特殊召唤1只融合怪兽
		Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
	elseif op==3 then
		e:SetCategory(CATEGORY_DISABLE)
		e:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_FUSION_SUMMON)
		-- 发送选择提示：提示控制者选择要无效效果的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISABLE)  --"请选择要无效的卡"
		-- 为第三项分支选取双方场上1张可被无效的表侧表示卡作为对象
		local g=Duel.SelectTarget(tp,aux.NegateAnyFilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,nil)
		-- 为第三项分支设置操作信息：宣告将使所选对象卡的效果无效
		Duel.SetOperationInfo(0,CATEGORY_DISABLE,g,1,0,0)
	end
end
-- ①效果的处理函数：根据发动时选择的分支号，分别执行特召「白鸦」怪兽、融合召唤「迪亚贝尔」融合怪兽或无效对象卡效果
function s.effop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if e:GetLabel()==1 then
		-- 确认执行第一项分支时自己主要怪兽区仍有空位
		if Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
			-- 发送选择提示：提示控制者选择要特殊召唤的「白鸦」怪兽
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
			-- 从自己手卡或墓地选择1只不受「王家长眠之谷」影响的可特召「白鸦」怪兽
			local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),tp,LOCATION_HAND+LOCATION_GRAVE,0,1,1,nil,e,tp)
			if g:GetCount()>0 then
				-- 将选中的「白鸦」怪兽以表侧表示特殊召唤到自己场上
				Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
			end
		end
	elseif e:GetLabel()==2 then
		local chkf=tp
		-- 效果处理阶段重新获取自己手卡·场上可用且不受此效果免疫的「白鸦」融合素材
		local mg1=Duel.GetFusionMaterial(tp):Filter(s.mfilter1,nil,e)
		-- 效果处理阶段获取自己额外卡组中可作为融合素材送去墓地的「白鸦」怪兽
		local mg2=Duel.GetMatchingGroup(s.mfilter2,tp,LOCATION_EXTRA,0,nil,e)
		mg1:Merge(mg2)
		-- 重新挂载融合素材区域数量上限的附加检查函数
		aux.FCheckAdditional=s.fcheck
		-- 重新挂载辅助素材组区域数量上限的检查函数
		aux.GCheckAdditional=s.gcheck
		-- 获取额外卡组中当前可用常规素材融合召唤的「迪亚贝尔」融合怪兽组
		local sg1=Duel.GetMatchingGroup(s.fspfilter,tp,LOCATION_EXTRA,0,nil,e,tp,mg1,nil,chkf)
		-- 清除融合素材附加检查函数
		aux.FCheckAdditional=nil
		-- 清除辅助素材组附加检查函数
		aux.GCheckAdditional=nil
		local mg3,sg2=nil,nil
		-- 检查自己是否受到连锁素材等特殊融合素材效果影响
		local ce=Duel.GetChainMaterial(tp)
		if ce~=nil then
			local fgroup=ce:GetTarget()
			mg3=fgroup(ce,e,tp)
			local mf=ce:GetValue()
			-- 获取额外卡组中当前可用替代融合素材效果融合召唤的「迪亚贝尔」融合怪兽组
			sg2=Duel.GetMatchingGroup(s.fspfilter,tp,LOCATION_EXTRA,0,nil,e,tp,mg3,mf,chkf)
		end
		if #sg1>0 or (sg2~=nil and #sg2>0) then
			local sg=sg1:Clone()
			if sg2 then sg:Merge(sg2) end
			::cancel::
			-- 发送选择提示：提示控制者选择要融合召唤的「迪亚贝尔」融合怪兽
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
			local tc=sg:Select(tp,1,1,nil):GetFirst()
			-- 判断所选融合怪兽是否走常规融合流程（而非连锁素材等替代融合流程）
			if sg1:IsContains(tc) and (sg2==nil or not sg2:IsContains(tc) or ce and not Duel.SelectYesNo(tp,ce:GetDescription())) then
				-- 挂载融合素材区域数量上限的附加检查函数以约束玩家选材
				aux.FCheckAdditional=s.fcheck
				-- 挂载辅助素材组区域数量上限的检查函数以约束玩家选材
				aux.GCheckAdditional=s.gcheck
				-- 让控制者选择符合区域上限条件的「白鸦」怪兽作为融合素材
				local mat=Duel.SelectFusionMaterial(tp,tc,mg1,nil,chkf)
				-- 选材完成后清除融合素材附加检查函数
				aux.FCheckAdditional=nil
				-- 选材完成后清除辅助素材组附加检查函数
				aux.GCheckAdditional=nil
				if #mat==0 then goto cancel end
				tc:SetMaterial(mat)
				-- 将所选融合素材作为融合召唤的素材因效果送去墓地
				Duel.SendtoGrave(mat,REASON_EFFECT+REASON_MATERIAL+REASON_FUSION)
				-- 插入效果中断点，使送去墓地与随后的融合召唤视为不同时处理
				Duel.BreakEffect()
				-- 将选中的「迪亚贝尔」怪兽以融合召唤的方式特殊召唤到自己场上
				Duel.SpecialSummon(tc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)
			elseif ce~=nil then
				-- 在适用连锁素材等替代效果时让控制者选择对应的融合素材
				local mat=Duel.SelectFusionMaterial(tp,tc,mg3,nil,chkf)
				if #mat==0 then goto cancel end
				local fop=ce:GetOperation()
				fop(ce,e,tp,tc,mat)
			end
			tc:CompleteProcedure()
		end
	elseif e:GetLabel()==3 then
		-- 获取第三项分支发动时指定的场上对象卡
		local tc=Duel.GetFirstTarget()
		if tc:IsFaceup() and tc:IsRelateToChain() and tc:IsCanBeDisabledByEffect(e,false) then
			-- 使该对象卡在此连锁中已发动的效果也一并无效化（若变为里侧表示则重置）
			Duel.NegateRelatedChain(tc,RESET_TURN_SET)
			-- 那张卡的效果直到回合结束时无效。
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e1:SetCode(EFFECT_DISABLE)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
			tc:RegisterEffect(e1)
			-- 那张卡的效果直到回合结束时无效。
			local e2=Effect.CreateEffect(c)
			e2:SetType(EFFECT_TYPE_SINGLE)
			e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e2:SetCode(EFFECT_DISABLE_EFFECT)
			e2:SetValue(RESET_TURN_SET)
			e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
			tc:RegisterEffect(e2)
			if tc:IsType(TYPE_TRAPMONSTER) then
				-- 那张卡的效果直到回合结束时无效。
				local e3=Effect.CreateEffect(c)
				e3:SetType(EFFECT_TYPE_SINGLE)
				e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
				e3:SetCode(EFFECT_DISABLE_TRAPMONSTER)
				e3:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
				tc:RegisterEffect(e3)
			end
		end
	end
end
