--アマゾネスの秘術
--not fully implemented
-- 效果：
-- （注：暂时无法正常使用）
-- 
-- 这个卡名的①②的效果1回合只能有1次使用其中任意1个。
-- ①：从自己的手卡·场上把「亚马逊」融合怪兽卡决定的融合素材怪兽送去墓地，把那1只融合怪兽从额外卡组融合召唤。
-- ②：自己主要阶段把墓地的这张卡除外才能发动。这个回合，自己把「亚马逊」融合怪兽融合召唤的场合只有1次，也能把自己的额外卡组1只「亚马逊」怪兽送去墓地作为融合素材。
local s,id,o=GetID()
-- 初始化卡片效果：注册①融合召唤效果 e1、②墓地除外付与额外卡组融合素材的效果 e2，并安装全局融合素材函数补丁（脚本头部已标注 not fully implemented）
function s.initial_effect(c)
	-- 【效果】这个卡名的①②的效果1回合只能有1次使用其中任意1个。①：从自己的手卡·场上把「亚马逊」融合怪兽卡决定的融合素材怪兽送去墓地，把那1只融合怪兽从额外卡组融合召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_FUSION_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMING_END_PHASE)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- 【效果】这个卡名的①②的效果1回合只能有1次使用其中任意1个。②：自己主要阶段把墓地的这张卡除外才能发动。这个回合，自己把「亚马逊」融合怪兽融合召唤的场合只有1次，也能把自己的额外卡组1只「亚马逊」怪兽送去墓地作为融合素材。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id)
	-- 使用公共代价函数 aux.bfgcost：检查墓地的这张卡能否作为代价除外，发动时将其表侧除外
	e2:SetCost(aux.bfgcost)
	e2:SetOperation(s.fusop)
	c:RegisterEffect(e2)
	-- 【LUA102误报说明】aux.fus_mat_hack_check 并非引擎内置 API，而是由本卡及 c2344618/c5370235/c72064891 共用的动态全局标记，用于防止重复安装融合素材补丁；注：该 hack 用于弥补 ocgcore(field.cpp:1939-1946) 不扫描额外卡组 EFFECT_EXTRA_FUSION_MATERIAL 的缺陷，但会覆盖全局函数并存在局限
	if not aux.fus_mat_hack_check then
		-- 将动态全局标记 aux.fus_mat_hack_check 设为 true，避免后续其他同类卡再次覆盖全局函数
		aux.fus_mat_hack_check=true
		-- 在 aux 表上动态定义过滤函数 aux.fus_mat_hack_exmat_filter：判断卡片 c 对其控制者是否带有 EFFECT_EXTRA_FUSION_MATERIAL 效果
		function aux.fus_mat_hack_exmat_filter(c)
			return c:IsHasEffect(EFFECT_EXTRA_FUSION_MATERIAL,c:GetControler())
		end
		-- 备份原始的 Duel.GetFusionMaterial 函数引用到全局变量 _GetFusionMaterial
		_GetFusionMaterial=Duel.GetFusionMaterial
		-- 覆盖全局 Duel.GetFusionMaterial(tp,loc)：在原有手卡·场上（及 ocgcore 扫描的魔陷区·墓地）素材基础上追加额外卡组中的额外融合素材
		function Duel.GetFusionMaterial(tp,loc)
			if loc==nil then loc=LOCATION_HAND+LOCATION_MZONE end
			local g=_GetFusionMaterial(tp,loc)
			-- 【LUA102误报说明】调用上方第31行动态挂载的 aux.fus_mat_hack_exmat_filter，从自己额外卡组筛出带有 EFFECT_EXTRA_FUSION_MATERIAL 的卡并入融合素材组；注：此处仅检查效果存在性，未按本次融合怪兽或次数限制做精细过滤
			local exg=Duel.GetMatchingGroup(aux.fus_mat_hack_exmat_filter,tp,LOCATION_EXTRA,0,nil)
			return g+exg
		end
		-- 备份原始的 Duel.SendtoGrave 函数引用到全局变量 _SendtoGrave
		_SendtoGrave=Duel.SendtoGrave
		-- 覆盖全局 Duel.SendtoGrave(tg,reason)：拦截融合素材组送墓操作，以补丁方式消耗额外融合素材效果次数并将墓地融合素材改为除外
		function Duel.SendtoGrave(tg,reason)
			-- 若送墓原因不是效果·融合素材或参数 tg 不是 Group，则直接回退调用原始 _SendtoGrave
			if reason~=REASON_EFFECT+REASON_MATERIAL+REASON_FUSION or aux.GetValueType(tg)~="Group" then
				return _SendtoGrave(tg,reason)
			end
			-- 【LUA102误报说明】调用动态挂载的 aux.fus_mat_hack_exmat_filter 从位于额外卡组或墓地的融合素材中取第1张带 EFFECT_EXTRA_FUSION_MATERIAL 的卡；注：该补丁存在明显局限——只取首个效果调用 UseCountLimit，若多张卡或多种额外素材效果同时生效将出错
			local tc=tg:Filter(Card.IsLocation,nil,LOCATION_EXTRA+LOCATION_GRAVE):Filter(aux.fus_mat_hack_exmat_filter,nil):GetFirst()
			if tc then
				local te=tc:IsHasEffect(EFFECT_EXTRA_FUSION_MATERIAL,tc:GetControler())
				te:UseCountLimit(tc:GetControler())
			end
			local rg=tg:Filter(Card.IsLocation,nil,LOCATION_GRAVE)
			tg:Sub(rg)
			local ct1=_SendtoGrave(tg,reason)
			-- 将原本位于墓地的融合素材组 rg 改为表侧除外并返回除外数量（此共用 hack 将所有墓地融合素材强制除外，影响全局融合卡，是该脚本标注未完全实现的原因之一）
			local ct2=Duel.Remove(rg,POS_FACEUP,reason)
			return ct1+ct2
		end
	end
end
-- ①效果融合素材过滤函数 s.filter1：检查素材卡不受当前魔法卡效果 e 影响
function s.filter1(c,e)
	return not c:IsImmuneToEffect(e)
end
-- ①效果融合怪兽过滤函数 s.filter2：检查额外卡组中的卡是否为满足连锁素材附加条件 f 的「亚马逊」（0x4）融合怪兽，且能按当前素材组融合召唤
function s.filter2(c,e,tp,m,f,chkf)
	return c:IsType(TYPE_FUSION) and c:IsSetCard(0x4) and (not f or f(c))
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false) and c:CheckFusionMaterial(m,nil,chkf)
end
-- ①效果发动检查函数 s.target：校验当前是否存在可融合召唤的「亚马逊」融合怪兽（兼容连锁素材效果），并登记特殊召唤操作信息
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local chkf=tp
		-- 获取自己当前可用的融合素材组（已包含上方补丁追加的额外卡组素材）
		local mg1=Duel.GetFusionMaterial(tp)
		-- 检查自己额外卡组是否存在可使用 mg1 融合召唤的「亚马逊」融合怪兽
		local res=Duel.IsExistingMatchingCard(s.filter2,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg1,nil,chkf)
		if not res then
			-- 若常规素材无法融合召唤，获取当前玩家受到的连锁素材类效果
			local ce=Duel.GetChainMaterial(tp)
			if ce~=nil then
				local fgroup=ce:GetTarget()
				local mg2=fgroup(ce,e,tp)
				local mf=ce:GetValue()
				-- 在存在连锁素材效果的场合，改用其素材组 mg2 与附加条件 mf 重新检查能否融合召唤「亚马逊」融合怪兽
				res=Duel.IsExistingMatchingCard(s.filter2,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg2,mf,chkf)
			end
		end
		return res
	end
	-- 设置操作信息：预计从自己额外卡组特殊召唤1只融合怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
-- ①效果处理函数 s.activate：收集融合素材与可融合召唤的「亚马逊」融合怪兽（兼容连锁素材），选择怪兽与素材后将其送去墓地并融合召唤
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local chkf=tp
	-- 获取自己当前可用的融合素材组，并按 s.filter1 过滤出不受此效果影响的卡
	local mg1=Duel.GetFusionMaterial(tp):Filter(s.filter1,nil,e)
	-- 从自己额外卡组筛选可使用 mg1 融合召唤的「亚马逊」融合怪兽集合 sg1
	local sg1=Duel.GetMatchingGroup(s.filter2,tp,LOCATION_EXTRA,0,nil,e,tp,mg1,nil,chkf)
	local mg2=nil
	local sg2=nil
	-- 获取当前玩家受到的连锁素材类效果
	local ce=Duel.GetChainMaterial(tp)
	if ce~=nil then
		local fgroup=ce:GetTarget()
		mg2=fgroup(ce,e,tp)
		local mf=ce:GetValue()
		-- 若存在连锁素材效果，筛选可使用其素材组 mg2 与附加条件 mf 融合召唤的「亚马逊」融合怪兽集合 sg2
		sg2=Duel.GetMatchingGroup(s.filter2,tp,LOCATION_EXTRA,0,nil,e,tp,mg2,mf,chkf)
	end
	if sg1:GetCount()>0 or (sg2~=nil and sg2:GetCount()>0) then
		local sg=sg1:Clone()
		if sg2 then sg:Merge(sg2) end
		-- 向玩家发出选择提示：请选择要特殊召唤的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		local tg=sg:Select(tp,1,1,nil)
		local tc=tg:GetFirst()
		-- 判断是否采用常规融合路径：所选怪兽属于 sg1，且不属于连锁素材集合 sg2（或玩家选择不使用连锁素材效果）
		if sg1:IsContains(tc) and (sg2==nil or not sg2:IsContains(tc) or not Duel.SelectYesNo(tp,ce:GetDescription())) then
			-- 让玩家从常规素材候选 mg1 中选择融合成目标怪兽 tc 所需的融合素材
			local mat1=Duel.SelectFusionMaterial(tp,tc,mg1,nil,chkf)
			tc:SetMaterial(mat1)
			-- 以效果·融合素材原因将所选素材送去墓地（实际会经过上方覆盖的 Duel.SendtoGrave 补丁处理）
			Duel.SendtoGrave(mat1,REASON_EFFECT+REASON_MATERIAL+REASON_FUSION)
			-- 中断效果处理，使融合素材送墓与后续的融合召唤视为不同时处理
			Duel.BreakEffect()
			-- 以融合召唤方式把所选「亚马逊」融合怪兽表侧表示特殊召唤到自己场上
			Duel.SpecialSummon(tc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)
		else
			-- 若选用连锁素材路径，让玩家从连锁素材效果提供的素材组 mg2 中选择融合素材
			local mat2=Duel.SelectFusionMaterial(tp,tc,mg2,nil,chkf)
			local fop=ce:GetOperation()
			fop(ce,e,tp,tc,mat2)
		end
		tc:CompleteProcedure()
	end
end
-- ②效果处理函数 s.fusop：为自己注册一个持续到回合结束的场效果 EFFECT_EXTRA_FUSION_MATERIAL，允许只有1次把额外卡组1只「亚马逊」怪兽送墓作为「亚马逊」融合召唤素材
function s.fusop(e,tp,eg,ep,ev,re,r,rp)
	-- 【效果】这个回合，自己把「亚马逊」融合怪兽融合召唤的场合只有1次，也能把自己的额外卡组1只「亚马逊」怪兽送去墓地作为融合素材。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetDescription(aux.Stringid(id,2))
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_EXTRA_FUSION_MATERIAL)
	e1:SetTargetRange(LOCATION_EXTRA,0)
	e1:SetCountLimit(1)
	e1:SetTarget(s.mttg)
	e1:SetValue(s.mtval)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 将该持续到回合结束的额外融合素材效果注册给玩家 tp
	Duel.RegisterEffect(e1,tp)
end
-- 额外融合素材影响对象过滤函数 s.mttg：限定额外卡组中可以送去墓地的「亚马逊」（0x4）怪兽
function s.mttg(e,c)
	return c:IsSetCard(0x4) and c:IsAbleToGrave()
end
-- 额外融合素材适用值函数 s.mtval：无指定融合怪兽 c 时返回 true；指定时要求该融合怪兽属于「亚马逊」（0x4）字段
function s.mtval(e,c)
	if not c then return true end
	return c:IsSetCard(0x4)
end
