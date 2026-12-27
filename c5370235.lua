--サイバー・ダーク・キメラ
--not fully implemented
-- 效果：
-- （注：暂时无法正常使用）
-- 
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：从手卡丢弃1张魔法·陷阱卡才能发动。从卡组把1张「力量结合」加入手卡。这个回合，自己不是龙族·机械族的「电子」怪兽不能作为融合素材，自己把怪兽融合召唤的场合只有1次，也能把自己墓地的怪兽除外作为融合素材。
-- ②：这张卡被送去墓地的场合才能发动。同名卡不在自己墓地存在的1只「电子暗黑」怪兽从卡组送去墓地。
function c5370235.initial_effect(c)
	-- 这个卡名的①的效果1回合只能使用1次。①：从手卡丢弃1张魔法·陷阱卡才能发动。从卡组把1张「力量结合」加入手卡。这个回合，自己不是龙族·机械族的「电子」怪兽不能作为融合素材，自己把怪兽融合召唤的场合只有1次，也能把自己墓地的怪兽除外作为融合素材。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(5370235,0))
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,5370235)
	e1:SetCost(c5370235.thcost)
	e1:SetTarget(c5370235.thtg)
	e1:SetOperation(c5370235.thop)
	c:RegisterEffect(e1)
	-- 这个卡名的②的效果1回合只能使用1次。②：这张卡被送去墓地的场合才能发动。同名卡不在自己墓地存在的1只「电子暗黑」怪兽从卡组送去墓地。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(5370235,1))
	e2:SetCategory(CATEGORY_TOGRAVE)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCountLimit(1,5370236)
	e2:SetTarget(c5370235.tgtg)
	e2:SetOperation(c5370235.tgop)
	c:RegisterEffect(e2)
	-- 检查全局aux.fus_mat_hack_check标记以防重复注入猴子补丁；此处LUA102为误报，该字段由本脚本运行时动态挂载到aux表
	if not aux.fus_mat_hack_check then
		-- 将aux.fus_mat_hack_check置为true，标记融合素材猴子补丁已安装
		aux.fus_mat_hack_check=true
		-- 动态定义辅助过滤函数aux.fus_mat_hack_exmat_filter，用于筛选受EFFECT_EXTRA_FUSION_MATERIAL影响的卡
		function aux.fus_mat_hack_exmat_filter(c)
			return c:IsHasEffect(EFFECT_EXTRA_FUSION_MATERIAL,c:GetControler())
		end
		-- 备份原始的Duel.GetFusionMaterial函数以便在覆写函数中调用
		_GetFusionMaterial=Duel.GetFusionMaterial
		-- 覆写全局Duel.GetFusionMaterial，使返回结果额外包含额外卡组中受EFFECT_EXTRA_FUSION_MATERIAL影响的卡
		function Duel.GetFusionMaterial(tp,loc)
			if loc==nil then loc=LOCATION_HAND+LOCATION_MZONE end
			local g=_GetFusionMaterial(tp,loc)
			-- 调用脚本动态定义的aux.fus_mat_hack_exmat_filter获取额外卡组中具备额外融合素材效果的卡；此处LUA102为误报，函数已在本块第32行动态定义
			local exg=Duel.GetMatchingGroup(aux.fus_mat_hack_exmat_filter,tp,LOCATION_EXTRA,0,nil)
			return g+exg
		end
		-- 备份原始的Duel.SendtoGrave函数以便在覆写函数中调用
		_SendtoGrave=Duel.SendtoGrave
		-- 覆写全局Duel.SendtoGrave，将融合召唤送墓的墓地素材改为除外并尝试扣减额外融合素材次数（会无差别拦截所有墓地融合素材，属临时hack实现）
		function Duel.SendtoGrave(tg,reason)
			-- 判断原因是否严格为效果·素材·融合且参数为Group，不满足时直接透传给原始Duel.SendtoGrave
			if reason~=REASON_EFFECT+REASON_MATERIAL+REASON_FUSION or aux.GetValueType(tg)~="Group" then
				return _SendtoGrave(tg,reason)
			end
			-- 从融合素材组中找出位于额外卡组或墓地且受EFFECT_EXTRA_FUSION_MATERIAL影响的第一张卡以调用UseCountLimit；此处LUA102为误报（aux函数已于第32行动态定义），但注意由于thop中e2未设SetCountLimit(1)，后续UseCountLimit实际无效
			local tc=tg:Filter(Card.IsLocation,nil,LOCATION_EXTRA+LOCATION_GRAVE):Filter(aux.fus_mat_hack_exmat_filter,nil):GetFirst()
			if tc then
				local te=tc:IsHasEffect(EFFECT_EXTRA_FUSION_MATERIAL,tc:GetControler())
				te:UseCountLimit(tc:GetControler())
			end
			local rg=tg:Filter(Card.IsLocation,nil,LOCATION_GRAVE)
			tg:Sub(rg)
			local ct1=_SendtoGrave(tg,reason)
			-- 将筛选出的墓地融合素材表侧表示除外，代替送去墓地
			local ct2=Duel.Remove(rg,POS_FACEUP,reason)
			return ct1+ct2
		end
	end
end
-- 过滤发动代价可丢弃的手卡：必须是魔法或陷阱卡且可以丢弃
function c5370235.costfilter(c)
	return c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsDiscardable()
end
-- ①效果发动代价：检查并从手卡丢弃1张魔法·陷阱卡
function c5370235.thcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己手卡是否存在至少1张可丢弃的魔法·陷阱卡
	if chk==0 then return Duel.IsExistingMatchingCard(c5370235.costfilter,tp,LOCATION_HAND,0,1,nil) end
	-- 让玩家选择并丢弃自己手卡中1张魔法·陷阱卡作为发动代价
	Duel.DiscardHand(tp,c5370235.costfilter,1,1,REASON_COST+REASON_DISCARD,nil)
end
-- 过滤检索目标卡：必须是「力量结合」(37630732)且能够加入手卡
function c5370235.thfilter(c)
	return c:IsCode(37630732) and c:IsAbleToHand()
end
-- ①效果发动合法性检查：确认卡组存在「力量结合」并登记检索操作信息
function c5370235.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己卡组是否存在至少1张可加入手卡的「力量结合」
	if chk==0 then return Duel.IsExistingMatchingCard(c5370235.thfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 设置操作信息：本次效果将从自己卡组把1张卡加入手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- ①效果处理：检索1张「力量结合」并向对方确认，随后对本回合施加融合素材自肃及墓地除外作为融合素材的附加效果（注意e2漏设SetCountLimit(1)，未真正实现“只有1次”限制）
function c5370235.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向玩家发送提示消息：请选择要加入手牌的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让玩家从自己卡组选择1张「力量结合」
	local g=Duel.SelectMatchingCard(tp,c5370235.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将选中的「力量结合」以效果原因加入手卡
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 向对方玩家展示确认刚刚加入手卡的卡片
		Duel.ConfirmCards(1-tp,g)
	end
	-- 这个回合，自己不是龙族·机械族的「电子」怪兽不能作为融合素材
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_BE_FUSION_MATERIAL)
	e1:SetProperty(EFFECT_FLAG_SET_AVAILABLE+EFFECT_FLAG_IGNORE_IMMUNE)
	e1:SetTargetRange(0xff,0xff)
	e1:SetTarget(c5370235.limittg)
	e1:SetValue(c5370235.fuslimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 在当前回合为发动玩家注册融合素材限制的场地永续效果
	Duel.RegisterEffect(e1,tp)
	-- 自己把怪兽融合召唤的场合只有1次，也能把自己墓地的怪兽除外作为融合素材。【脚本缺陷】此处e2未调用SetCountLimit(1)，ocgcore的dec_count因未设EFFECT_FLAG_COUNT_LIMIT会直接返回，导致UseCountLimit无效，“只有1次”限制实际未生效
	local e2=Effect.CreateEffect(e:GetHandler())
	e2:SetDescription(aux.Stringid(5370235,2))
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_EXTRA_FUSION_MATERIAL)
	e2:SetTargetRange(LOCATION_GRAVE,0)
	e2:SetTarget(c5370235.mttg)
	e2:SetValue(1)
	e2:SetReset(RESET_PHASE+PHASE_END)
	-- 在当前回合为发动玩家注册允许墓地怪兽作为融合素材的场地永续效果（因未设SetCountLimit(1)，脚本头已标注not fully implemented）
	Duel.RegisterEffect(e2,tp)
end
-- 筛选被禁止作为融合素材的怪兽：非「电子」字段或非龙族·机械族的怪兽均受限制
function c5370235.limittg(e,c)
	return not (c:IsRace(RACE_DRAGON+RACE_MACHINE) and c:IsSetCard(0x93))
end
-- 限制适用对象：仅当要融合召唤的怪兽控制者是效果发动玩家时才禁止上述怪兽作为融合素材
function c5370235.fuslimit(e,c,sumtype)
	if not c then return false end
	return c:IsControler(e:GetHandlerPlayer())
end
-- 筛选可作为额外融合素材的墓地卡：必须是怪兽且能够被除外
function c5370235.mttg(e,c)
	return c:IsType(TYPE_MONSTER) and c:IsAbleToRemove()
end
-- 过滤②效果的堆墓目标卡：必须是「电子暗黑」怪兽、墓地中不存在同名卡且可以送去墓地
function c5370235.tgfilter(c,tp)
	return c:IsSetCard(0x4093) and c:IsType(TYPE_MONSTER)
		-- 检查自己墓地是否不存在该卡的同名卡，并确认其能够送去墓地
		and not Duel.IsExistingMatchingCard(Card.IsCode,tp,LOCATION_GRAVE,0,1,nil,c:GetCode()) and c:IsAbleToGrave()
end
-- ②效果发动合法性检查：确认卡组存在满足条件的「电子暗黑」怪兽并登记送去墓地操作信息
function c5370235.tgtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己卡组是否存在至少1只墓地没有同名卡且可送墓的「电子暗黑」怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(c5370235.tgfilter,tp,LOCATION_DECK,0,1,nil,tp) end
	-- 设置操作信息：本次效果将从自己卡组把1张卡送去墓地
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_DECK)
end
-- ②效果处理：让玩家从卡组选择1只满足条件的「电子暗黑」怪兽送去墓地
function c5370235.tgop(e,tp,eg,ep,ev,re,r,rp)
	-- 向玩家发送提示消息：请选择要送去墓地的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让玩家从自己卡组选择1只墓地没有同名卡的「电子暗黑」怪兽
	local g=Duel.SelectMatchingCard(tp,c5370235.tgfilter,tp,LOCATION_DECK,0,1,1,nil,tp)
	if g:GetCount()>0 then
		-- 将选中的怪兽以效果原因送去墓地
		Duel.SendtoGrave(g,REASON_EFFECT)
	end
end
