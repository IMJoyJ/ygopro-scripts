--刻まれし魔の大聖棺
-- 效果：
-- 包含恶魔族·光属性怪兽的怪兽2只
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：自己主要阶段才能发动。自己墓地的怪兽作为融合素材回到卡组，把1只恶魔族融合怪兽融合召唤。
-- ②：以连接怪兽以外的自己场上1只恶魔族·光属性怪兽为对象才能发动。从自己的场上·墓地把这张卡当作持有以下效果的装备魔法卡使用给那只自己怪兽装备。
-- ●对方不能把装备怪兽作为效果的对象。
local s,id,o=GetID()
-- 初始化卡片效果：注册连接召唤手续与苏生限制，并注册①墓地融合召唤起动效果与②自身装备起动效果
function s.initial_effect(c)
	-- 注册连接召唤手续：任意怪兽2只（连接素材检查函数s.lcheck要求至少包含1只恶魔族·光属性怪兽）
	aux.AddLinkProcedure(c,nil,2,2,s.lcheck)
	c:EnableReviveLimit()
	-- ①：自己主要阶段才能发动。自己墓地的怪兽作为融合素材回到卡组，把1只恶魔族融合怪兽融合召唤。（这个卡名的①②的效果1回合各能使用1次）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"融合效果"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_FUSION_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- ②：以连接怪兽以外的自己场上1只恶魔族·光属性怪兽为对象才能发动。从自己的场上·墓地把这张卡当作持有以下效果的装备魔法卡使用给那只自己怪兽装备。（这个卡名的①②的效果1回合各能使用1次）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"装备效果"
	e2:SetCategory(CATEGORY_EQUIP)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_GRAVE+LOCATION_MZONE)
	e2:SetCountLimit(1,id+o)
	e2:SetTarget(s.eqtg)
	e2:SetOperation(s.eqop)
	c:RegisterEffect(e2)
end
s.fusion_effect=true
-- 连接素材整组校验函数：要求素材组g中至少存在1只满足mfilter（恶魔族·光属性）的怪兽
function s.lcheck(g)
	return g:IsExists(s.mfilter,1,nil)
end
-- 连接素材单体筛选函数：检查怪兽连接种族为恶魔族且连接属性为光属性
function s.mfilter(c)
	return c:IsLinkRace(RACE_FIEND) and c:IsLinkAttribute(ATTRIBUTE_LIGHT)
end
-- 融合素材初筛函数（用于发动检查）：筛选怪兽卡且可以被送回卡组的卡片
function s.filter0(c)
	return c:IsType(TYPE_MONSTER) and c:IsAbleToDeck()
end
-- 融合素材过滤函数（用于效果处理）：筛选怪兽卡、不受当前效果免疫且可以被送回卡组的卡片
function s.filter1(c,e)
	return c:IsType(TYPE_MONSTER) and not c:IsImmuneToEffect(e) and c:IsAbleToDeck()
end
-- 融合怪兽筛选函数：筛选恶魔族融合怪兽，满足额外限制f，能以融合召唤方式特殊召唤且能用素材组m完成融合素材检查
function s.filter2(c,e,tp,m,f,chkf)
	return c:IsType(TYPE_FUSION) and c:IsRace(RACE_FIEND) and (not f or f(c))
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false) and c:CheckFusionMaterial(m,nil,chkf)
end
-- ①效果发动检查与操作信息设置：检查自己墓地（或受连锁素材效果影响时）能否融合召唤1只恶魔族融合怪兽，并设置特殊召唤与回卡组操作信息
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local chkf=tp
		-- 获取自己墓地中满足filter0（可回卡组的怪兽）的卡片组作为融合素材mg1
		local mg1=Duel.GetMatchingGroup(s.filter0,tp,LOCATION_GRAVE,0,nil)
		-- 检查额外卡组是否存在可用mg1融合召唤的恶魔族融合怪兽
		local res=Duel.IsExistingMatchingCard(s.filter2,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg1,nil,chkf)
		if not res then
			-- 获取自己玩家受到的连锁素材效果（Duel.GetChainMaterial）
			local ce=Duel.GetChainMaterial(tp)
			if ce~=nil then
				local fgroup=ce:GetTarget()
				local mg3=fgroup(ce,e,tp)
				local mf=ce:GetValue()
				-- 在连锁素材效果存在时，检查额外卡组是否存在可用mg3且满足mf的恶魔族融合怪兽
				res=Duel.IsExistingMatchingCard(s.filter2,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg3,mf,chkf)
			end
		end
		return res
	end
	-- 设置当前连锁的CATEGORY_SPECIAL_SUMMON操作信息（位置额外卡组，数量1）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
	-- 设置当前连锁的CATEGORY_TODECK操作信息（数量1）；【细节提示】卡文①仅使用自己墓地的怪兽作为融合素材，但此处位置参数写了LOCATION_HAND+LOCATION_MZONE+LOCATION_GRAVE（疑为通用融合模板残留，建议收窄为LOCATION_GRAVE）
	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,1,tp,LOCATION_HAND+LOCATION_MZONE+LOCATION_GRAVE)
end
-- ①效果处理函数：获取墓地（排除王家长眠之谷限制）或连锁素材效果的可用素材，选择1只恶魔族融合怪兽，将融合素材洗回卡组并执行融合召唤（或执行连锁素材的自定义操作）
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local chkf=tp
	-- 获取自己墓地中不受王家长眠之谷限制且满足filter1的融合素材怪兽组mg1
	local mg1=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.filter1),tp,LOCATION_GRAVE,0,nil,e)
	-- 获取额外卡组中可用mg1融合召唤的全部恶魔族融合怪兽组sg1
	local sg1=Duel.GetMatchingGroup(s.filter2,tp,LOCATION_EXTRA,0,nil,e,tp,mg1,nil,chkf)
	local mg3=nil
	local sg2=nil
	-- 获取自己玩家受到的连锁素材效果（Duel.GetChainMaterial）
	local ce=Duel.GetChainMaterial(tp)
	if ce~=nil then
		local fgroup=ce:GetTarget()
		mg3=fgroup(ce,e,tp)
		local mf=ce:GetValue()
		-- 在连锁素材效果存在时，获取可用mg3融合召唤的恶魔族融合怪兽组sg2
		sg2=Duel.GetMatchingGroup(s.filter2,tp,LOCATION_EXTRA,0,nil,e,tp,mg3,mf,chkf)
	end
	if sg1:GetCount()>0 or (sg2~=nil and sg2:GetCount()>0) then
		local sg=sg1:Clone()
		if sg2 then sg:Merge(sg2) end
		-- 向自己玩家发送提示消息：请选择要特殊召唤的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		local tg=sg:Select(tp,1,1,nil)
		local tc=tg:GetFirst()
		-- 判断是否走常规墓地回卡组融合分支（若该怪兽同时在sg2中，则让玩家选择是否使用连锁素材效果）
		if sg1:IsContains(tc) and (sg2==nil or not sg2:IsContains(tc) or not Duel.SelectYesNo(tp,ce:GetDescription())) then
			-- 让玩家从mg1中选择融合怪兽tc对应的融合素材mat1
			local mat1=Duel.SelectFusionMaterial(tp,tc,mg1,nil,chkf)
			tc:SetMaterial(mat1)
			if mat1:IsExists(s.fdfilter,1,nil) then
				local cg=mat1:Filter(s.fdfilter,nil)
				-- 若素材包含里侧怪兽或手卡（模板兼容分支），向对方玩家确认这些卡片
				Duel.ConfirmCards(1-tp,cg)
			end
			if mat1:IsExists(s.gdfilter,1,nil) then
				local gg=mat1:Filter(s.gdfilter,nil)
				-- 若素材包含场上表侧怪兽或墓地怪兽，向双方显示被选取的提示动画
				Duel.HintSelection(gg)
			end
			-- 将选中的融合素材mat1以融合素材效果原因洗回持有者卡组（SEQ_DECKSHUFFLE）
			Duel.SendtoDeck(mat1,nil,SEQ_DECKSHUFFLE,REASON_EFFECT+REASON_MATERIAL+REASON_FUSION)
			-- 中断当前效果，使回卡组与之后的融合召唤视为不同时处理
			Duel.BreakEffect()
			-- 将选中的融合怪兽tc以融合召唤方式（SUMMON_TYPE_FUSION）表侧表示特殊召唤到自己场上
			Duel.SpecialSummon(tc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)
		else
			-- 走连锁素材分支时，让玩家从mg3中选择融合怪兽tc对应的融合素材mat2
			local mat2=Duel.SelectFusionMaterial(tp,tc,mg3,nil,chkf)
			local fop=ce:GetOperation()
			fop(ce,e,tp,tc,mat2)
		end
		tc:CompleteProcedure()
	end
end
-- ②效果对象筛选函数：筛选自己场上表侧表示、恶魔族·光属性且不是连接怪兽的怪兽
function s.eqfilter(c)
	return c:IsFaceup() and c:IsRace(RACE_FIEND) and c:IsAttribute(ATTRIBUTE_LIGHT) and not c:IsType(TYPE_LINK)
end
-- ②效果发动检查与对象选择：确认自己魔陷区有空位且自己怪兽区存在符合条件的恶魔族·光属性非连接怪兽
function s.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and s.eqfilter(chkc) end
	-- 发动条件检查：确认自己魔陷区至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 发动条件检查：确认自己怪兽区存在至少1只满足eqfilter且可成为效果对象的怪兽
		and Duel.IsExistingTarget(s.eqfilter,tp,LOCATION_MZONE,0,1,nil) end
	-- 向自己玩家发送提示消息：请选择要装备的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让玩家从自己怪兽区选择1只满足eqfilter的怪兽作为连锁对象
	Duel.SelectTarget(tp,s.eqfilter,tp,LOCATION_MZONE,0,1,1,nil)
	-- 设置当前连锁的CATEGORY_EQUIP操作信息，目标为这张卡本身（数量1）
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,e:GetHandler(),1,0,0)
	-- 设置当前连锁的CATEGORY_LEAVE_GRAVE操作信息，目标为这张卡本身（数量1）
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,e:GetHandler(),1,0,0)
end
-- ②效果处理函数：若本卡仍与效果保持联系、表侧且由自己控制，在魔陷区空位或对象无效时送墓；否则将本卡装备给对象怪兽，并赋予装备限制与对方不能取对象抗性
function s.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁指定的第一个对象怪兽
	local tc=Duel.GetFirstTarget()
	if c:IsRelateToEffect(e) and c:IsFaceup() and c:IsControler(tp) then
		-- 检查是否无法完成装备：自己魔陷区无空位、对象变为里侧、对象失去与效果的联系、对象控制权转移给对方或对象已不在怪兽区
		if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 or tc:IsFacedown() or not tc:IsRelateToEffect(e) or tc:IsControler(1-tp) or not tc:IsLocation(LOCATION_MZONE) then
			-- 无法装备时以REASON_EFFECT将这张卡本身送去墓地
			Duel.SendtoGrave(c,REASON_EFFECT)
			return
		end
		-- 执行Duel.Equip把这张卡装备给对象怪兽tc，若装备失败则直接返回
		if not Duel.Equip(tp,c,tc) then return end
		-- 为作为装备卡的这张卡动态注册不可无效的EFFECT_EQUIP_LIMIT，仅限装备给原本指定的对象怪兽tc
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_EQUIP_LIMIT)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetLabelObject(tc)
		e1:SetValue(s.eqlimit)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		c:RegisterEffect(e1)
		-- ●对方不能把装备怪兽作为效果的对象。（动态注册EFFECT_TYPE_EQUIP类型的EFFECT_CANNOT_BE_EFFECT_TARGET）
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_EQUIP)
		-- 【真实脚本缺陷/YGO317】该装备型取对象抗性效果e2（EFFECT_CANNOT_BE_EFFECT_TARGET）缺少EFFECT_FLAG_IGNORE_IMMUNE；在ocgcore中，若装备怪兽本身不受卡效果影响（全抗），filter_effect会默认忽略不带EFFECT_FLAG_IGNORE_IMMUNE的外部抗性效果，导致全抗怪兽反而无法正常适用「对方不能把装备怪兽作为效果的对象」。应补充e2:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
		e2:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
		-- 设置取对象抗性的过滤值函数为aux.tgoval，仅禁止对方玩家把装备怪兽作为效果的对象
		e2:SetValue(aux.tgoval)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD)
		c:RegisterEffect(e2)
	end
end
-- 装备限制判定函数：判断怪兽c是否等于之前通过LabelObject记录的指定对象怪兽
function s.eqlimit(e,c)
	return c==e:GetLabelObject()
end
-- 里侧/手卡素材判定辅助函数（通用融合模板残留函数，本卡仅墓地素材一般不会命中）
function s.fdfilter(c)
	return c:IsLocation(LOCATION_MZONE) and c:IsFacedown() or c:IsLocation(LOCATION_HAND)
end
-- 表侧/墓地素材判定辅助函数：判断卡片c是否为场上表侧表示或位于墓地，用于触发Duel.HintSelection提示
function s.gdfilter(c)
	return c:IsLocation(LOCATION_MZONE) and c:IsFaceup() or c:IsLocation(LOCATION_GRAVE)
end
