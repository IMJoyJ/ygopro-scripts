--オスティナート
-- 效果：
-- ①：自己场上没有怪兽存在的场合才能发动。从自己的手卡·卡组把「幻奏」融合怪兽卡决定的2只融合素材怪兽送去墓地，把那1只融合怪兽从额外卡组融合召唤。这个回合的结束阶段，这个效果融合召唤的怪兽破坏，若那一组融合素材怪兽在自己墓地齐集，可以把那一组特殊召唤。
function c9113513.initial_effect(c)
	-- ①：自己场上没有怪兽存在的场合才能发动。从自己的手卡·卡组把「幻奏」融合怪兽卡决定的2只融合素材怪兽送去墓地，把那1只融合怪兽从额外卡组融合召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_FUSION_SUMMON+CATEGORY_DECKDES+CATEGORY_GRAVE_SPSUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCondition(c9113513.condition)
	e1:SetTarget(c9113513.target)
	e1:SetOperation(c9113513.activate)
	c:RegisterEffect(e1)
end
-- 定义发动条件函数：要求自己怪兽区域不存在任何怪兽。
function c9113513.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 检查玩家tp的怪兽区域内卡片数量是否为0。
	return Duel.GetFieldGroupCount(tp,LOCATION_MZONE,0)==0
end
-- 定义第一只融合素材过滤函数：必须是怪兽且能成为融合素材，并且素材组mg中存在另1只满足filter2的卡可与之配对。
function c9113513.filter1(c,e,tp,mg,f,chkf)
	return c:IsType(TYPE_MONSTER) and c:IsCanBeFusionMaterial()
		and mg:IsExists(c9113513.filter2,1,c,e,tp,c,f,chkf)
end
-- 定义第二只融合素材过滤函数：必须是怪兽且能成为融合素材，并与第一只素材mc组成2张素材组后，额外卡组中存在可借此融合召唤的「幻奏」融合怪兽。
function c9113513.filter2(c,e,tp,mc,f,chkf)
	local mg=Group.FromCards(c,mc)
	return c:IsType(TYPE_MONSTER) and c:IsCanBeFusionMaterial()
		-- 检查tp额外卡组中是否存在能用{c,mc}这2张卡融合召唤的「幻奏」融合怪兽。
		and Duel.IsExistingMatchingCard(c9113513.ffilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg,f,chkf)
end
-- 定义额外卡组融合怪兽过滤函数：必须是「幻奏」字段的融合怪兽、满足额外融合限制f、能以融合召唤方式特殊召唤且能以素材组m完成融合素材检查。
function c9113513.ffilter(c,e,tp,m,f,chkf)
	return c:IsType(TYPE_FUSION) and c:IsSetCard(0x9b) and (not f or f(c))
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false) and c:CheckFusionMaterial(m,nil,chkf)
end
-- 发动时的Target函数：检查手卡·卡组中是否存在能组成2只融合素材的组合（若无则尝试连锁素材效果GetChainMaterial提供的素材组），并登记从额外卡组特殊召唤1只怪兽的操作信息。
function c9113513.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local chkf=tp
		-- 获取tp手卡与卡组中的全部卡片作为候选素材集mg1（后续由filter1/filter2校验怪兽类型与融合素材资格）。
		local mg1=Duel.GetMatchingGroup(nil,tp,LOCATION_HAND+LOCATION_DECK,0,nil)
		local res=mg1:IsExists(c9113513.filter1,1,nil,e,tp,mg1,nil,chkf)
		if not res then
			-- 获取作用于玩家tp的连锁素材（Chain Material）效果。
			local ce=Duel.GetChainMaterial(tp)
			if ce~=nil then
				local fgroup=ce:GetTarget()
				local mg2=fgroup(ce,e,tp)
				local mf=ce:GetValue()
				res=mg2:IsExists(c9113513.filter1,1,nil,e,tp,mg2,mf,chkf)
			end
		end
		return res
	end
	-- 登记当前连锁的特殊召唤操作信息，标明预计从tp额外卡组特殊召唤1只怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
-- 定义处理阶段手卡·卡组候选素材过滤函数：筛选能作为融合素材且不受本卡效果影响的卡。关于静态分析YGO318提示：本函数虽未显式写c:IsType(TYPE_MONSTER)，但仅用于生成初始候选组mg1；下游所有筛选与选择（g1=mg1:Filter(filter1,...)、mg1:FilterSelect(filter1/filter2,...)及filter1内部调用filter2）均已严格校验c:IsType(TYPE_MONSTER) and c:IsCanBeFusionMaterial()，故魔陷卡不会误被选作融合素材，属静态分析误报（无实际缺陷）。
function c9113513.filter0(c,e)
	return c:IsCanBeFusionMaterial() and not c:IsImmuneToEffect(e)
end
-- 效果处理函数（activate）：重新采集手卡·卡组可用素材及连锁素材效果，让玩家选择2只素材与1只「幻奏」融合怪兽执行融合召唤；成功后为该融合怪兽打上标记并注册回合结束阶段破坏并可选苏生素材的延迟效果。
function c9113513.activate(e,tp,eg,ep,ev,re,r,rp)
	local chkf=tp
	-- 获取tp手卡与卡组中满足filter0的卡片组作为候选素材集mg1（具体怪兽与配对校验由filter1/filter2完成）。
	local mg1=Duel.GetMatchingGroup(c9113513.filter0,tp,LOCATION_HAND+LOCATION_DECK,0,nil,e)
	local g1=mg1:Filter(c9113513.filter1,nil,e,tp,mg1,nil,chkf)
	local mg2=nil
	local g2=nil
	-- 获取处理时作用于玩家tp的连锁素材（Chain Material）效果。
	local ce=Duel.GetChainMaterial(tp)
	if ce~=nil then
		local fgroup=ce:GetTarget()
		mg2=fgroup(ce,e,tp)
		local mf=ce:GetValue()
		g2=mg2:Filter(c9113513.filter1,nil,e,tp,mg2,mf,chkf)
	end
	local tc=nil
	-- 若存在可用的连锁素材组合且（常规素材无可用组合，或玩家选择使用连锁素材效果），则进入连锁素材分支。
	if g2~=nil and g2:GetCount()>0 and (g1:GetCount()==0 or Duel.SelectYesNo(tp,ce:GetDescription())) then
		local mf=ce:GetValue()
		-- 向操作玩家tp发送提示消息，提示其选择第1张融合素材（连锁素材分支）。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FMATERIAL)  --"请选择要作为融合素材的卡"
		local sg1=mg2:FilterSelect(tp,c9113513.filter1,1,1,nil,e,tp,mg2,mf,chkf)
		-- 向操作玩家tp发送提示消息，提示其选择第2张融合素材（连锁素材分支）。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FMATERIAL)  --"请选择要作为融合素材的卡"
		local sg2=mg2:FilterSelect(tp,c9113513.filter2,1,1,nil,e,tp,sg1:GetFirst(),mf,chkf)
		sg1:Merge(sg2)
		-- 向操作玩家tp发送提示消息，提示其选择要特殊召唤的融合怪兽（连锁素材分支）。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 让玩家tp从额外卡组选择1只满足ffilter条件的「幻奏」融合怪兽（连锁素材分支）。
		local sg=Duel.SelectMatchingCard(tp,c9113513.ffilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp,sg1,mf,chkf)
		tc=sg:GetFirst()
		local fop=ce:GetOperation()
		fop(ce,e,tp,tc,sg1)
	elseif g1:GetCount()>0 then
		-- 向操作玩家tp发送提示消息，提示其选择第1张融合素材（常规分支）。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FMATERIAL)  --"请选择要作为融合素材的卡"
		local sg1=mg1:FilterSelect(tp,c9113513.filter1,1,1,nil,e,tp,mg1,nil,chkf)
		-- 向操作玩家tp发送提示消息，提示其选择第2张融合素材（常规分支）。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FMATERIAL)  --"请选择要作为融合素材的卡"
		local sg2=mg1:FilterSelect(tp,c9113513.filter2,1,1,nil,e,tp,sg1:GetFirst(),nil,chkf)
		sg1:Merge(sg2)
		-- 向操作玩家tp发送提示消息，提示其选择要特殊召唤的融合怪兽（常规分支）。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 让玩家tp从额外卡组选择1只满足ffilter条件的「幻奏」融合怪兽（常规分支）。
		local sg=Duel.SelectMatchingCard(tp,c9113513.ffilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp,sg1,nil,chkf)
		tc=sg:GetFirst()
		tc:SetMaterial(sg1)
		-- 以效果、素材、融合原因将选定的2只融合素材送去墓地。
		Duel.SendtoGrave(sg1,REASON_EFFECT+REASON_MATERIAL+REASON_FUSION)
		-- 执行BreakEffect中断，使融合素材送墓与后续融合怪兽特殊召唤视为不同时处理。
		Duel.BreakEffect()
		-- 将选定的融合怪兽tc以融合召唤方式表侧表示特殊召唤到tp场上。
		Duel.SpecialSummon(tc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)
	end
	if tc then
		tc:RegisterFlagEffect(9113513,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,0,1)
		tc:CompleteProcedure()
		-- 这个回合的结束阶段，这个效果融合召唤的怪兽破坏，若那一组融合素材怪兽在自己墓地齐集，可以把那一组特殊召唤。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e1:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
		e1:SetCode(EVENT_PHASE+PHASE_END)
		e1:SetCountLimit(1)
		e1:SetLabelObject(tc)
		e1:SetCondition(c9113513.descon)
		e1:SetOperation(c9113513.desop)
		e1:SetReset(RESET_PHASE+PHASE_END)
		-- 将结束阶段破坏并可选苏生融合素材的持续效果注册给玩家tp。
		Duel.RegisterEffect(e1,tp)
	end
end
-- 定义结束阶段效果的Condition函数：检查LabelObject记录的融合怪兽仍持有标记9113513，否则自动重置并放弃处理。
function c9113513.descon(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetLabelObject()
	if tc:GetFlagEffect(9113513)~=0 then
		return true
	else
		e:Reset()
		return false
	end
end
-- 定义融合素材苏生过滤函数：要求位于tp墓地、因融合且作为tc的素材进入墓地、可被特殊召唤，并符合该融合怪兽的素材构成校验。
function c9113513.mgfilter(c,e,tp,fusc,mg)
	return c:IsControler(tp) and c:IsLocation(LOCATION_GRAVE)
		and c:GetReason()&(REASON_FUSION+REASON_MATERIAL)==(REASON_FUSION+REASON_MATERIAL) and c:GetReasonCard()==fusc
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
		and fusc:CheckFusionMaterial(mg,c,PLAYER_NONE,true)
end
-- 定义结束阶段效果的Operation函数：破坏该融合怪兽后，若其为融合召唤且全部素材均在墓地齐集（受王家长眠之谷过滤）、自己怪兽区空位足够且未受「青眼精灵龙」限制，则询问玩家是否将那一组素材特殊召唤。
function c9113513.desop(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetLabelObject()
	local mg=tc:GetMaterial()
	local sumtype=tc:GetSummonType()
	-- 以效果原因破坏标记的融合怪兽tc，并判断破坏是否成功。
	if Duel.Destroy(tc,REASON_EFFECT)~=0
		and bit.band(sumtype,SUMMON_TYPE_FUSION)==SUMMON_TYPE_FUSION and mg:GetCount()>0
		-- 检查tp怪兽区域可用空位是否不少于融合素材的数量（确保能全部同时苏生）。
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>=mg:GetCount()
		-- 检查全部融合素材是否均在墓地满足mgfilter且不受王家长眠之谷影响（即全部齐集且可苏生）。
		and mg:IsExists(aux.NecroValleyFilter(c9113513.mgfilter),mg:GetCount(),nil,e,tp,tc,mg)
		-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
		and not Duel.IsPlayerAffectedByEffect(tp,59822133)
		-- 询问玩家tp是否将该组融合素材怪兽特殊召唤。
		and Duel.SelectYesNo(tp,aux.Stringid(9113513,0)) then  --"是否把融合素材怪兽特殊召唤？"
		-- 将那一组融合素材怪兽全部以表侧表示特殊召唤到tp场上。
		Duel.SpecialSummon(mg,0,tp,tp,false,false,POS_FACEUP)
	end
end
