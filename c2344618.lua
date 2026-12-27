--月光舞踏会
-- 效果：
-- （注：暂时无法正常使用）
-- 
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡发动的回合的自己主要阶段才能发动。从卡组把1只「月光」怪兽送去墓地。
-- ②：自己把「月光」怪兽融合召唤的场合才能发动。自己的墓地·除外状态的1张「融合」加入手卡。那之后，可以选自己1张手卡丢弃。那个场合，这个回合，自己把「月光」怪兽融合召唤的场合只有1次，也能把自己墓地的怪兽除外作为融合素材。
local s,id,o=GetID()
-- 初始化卡片效果：记述卡名「融合」，注册永续魔法发动及①②效果，并通过全局一次性覆写Duel.GetFusionMaterial与Duel.SendtoGrave处理额外/墓地融合素材（注：卡文标明暂时无法正常使用，且脚本存在SetValue覆盖、缺失CountLimit及丢弃第二返回值等多处缺陷）
function s.initial_effect(c)
	-- 记录这张卡的效果文本中记述有卡名「融合」（24094653）
	aux.AddCodeList(c,24094653)
	-- 永续魔法的发动效果，发动时通过s.reg给自身注册本回合有效标识以标记发动当回合
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCost(s.reg)
	c:RegisterEffect(e1)
	-- 这个卡名的①的效果1回合只能使用1次。①：这张卡发动的回合的自己主要阶段才能发动。从卡组把1只「月光」怪兽送去墓地。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))  --"送去墓地"
	e2:SetCategory(CATEGORY_TOGRAVE)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1,id)
	e2:SetCondition(s.tgcon)
	e2:SetTarget(s.tgtg)
	e2:SetOperation(s.tgop)
	c:RegisterEffect(e2)
	-- 这个卡名的②的效果1回合只能使用1次。②：自己把「月光」怪兽融合召唤的场合才能发动。自己的墓地·除外状态的1张「融合」加入手卡。
	local e3=Effect.CreateEffect(c)
	e3:SetCategory(CATEGORY_TOHAND+CATEGORY_GRAVE_ACTION+CATEGORY_HANDES_SELF)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCountLimit(1,id+o)
	e3:SetCondition(s.thcon)
	e3:SetTarget(s.thtg)
	e3:SetOperation(s.thop)
	c:RegisterEffect(e3)
	-- 检查是否已挂载过融合素材覆写标记，确保全局只覆写一次；aux.fus_mat_hack_check为脚本在下一行动态写入aux表的自定义标记，LUA102属静态分析误报
	if not aux.fus_mat_hack_check then
		-- 将自定义全局初始化标记置为true，避免重复嵌套覆写
		aux.fus_mat_hack_check=true
		-- 在aux表动态定义辅助过滤函数，判定卡片是否受控制者仍有可用次数的EFFECT_EXTRA_FUSION_MATERIAL效果影响
		function aux.fus_mat_hack_exmat_filter(c)
			return c:IsHasEffect(EFFECT_EXTRA_FUSION_MATERIAL,c:GetControler())
		end
		-- 将原版Duel.GetFusionMaterial保存至全局变量_GetFusionMaterial（临时全局hook写法）
		_GetFusionMaterial=Duel.GetFusionMaterial
		-- 覆写全局Duel.GetFusionMaterial以追加额外卡组可用融合素材；【脚本缺陷】原版C++接口(ocgcore/libduel.cpp:3424-3427)返回(material_all, material_base)两个Group，此处return g+exg丢掉了第二个返回值
		function Duel.GetFusionMaterial(tp,loc)
			if loc==nil then loc=LOCATION_HAND+LOCATION_MZONE end
			local g=_GetFusionMaterial(tp,loc)
			-- 获取自己额外卡组中受EFFECT_EXTRA_FUSION_MATERIAL影响的怪兽组（墓地素材已在ocgcore/field.cpp:1943-1946中自动加入）；aux.fus_mat_hack_exmat_filter为第39行自定义函数，LUA102属静态分析误报
			local exg=Duel.GetMatchingGroup(aux.fus_mat_hack_exmat_filter,tp,LOCATION_EXTRA,0,nil)
			return g+exg
		end
		-- 将原版Duel.SendtoGrave保存至全局变量_SendtoGrave（临时全局hook写法）
		_SendtoGrave=Duel.SendtoGrave
		-- 覆写全局Duel.SendtoGrave：在融合效果送墓素材时处理额外素材次数消耗，并将墓地素材改作除外处理
		function Duel.SendtoGrave(tg,reason)
			-- 非“效果+融合素材”原因或参数不是Group时，直接透传调用原版Duel.SendtoGrave
			if reason~=REASON_EFFECT+REASON_MATERIAL+REASON_FUSION or aux.GetValueType(tg)~="Group" then
				return _SendtoGrave(tg,reason)
			end
			-- 从位于额外卡组或墓地的融合素材中取第一张受EFFECT_EXTRA_FUSION_MATERIAL影响的怪兽以消耗次数；aux.fus_mat_hack_exmat_filter为第39行自定义函数，LUA102属静态分析误报（另注：e1未设SetCountLimit，UseCountLimit实际上不会生效）
			local tc=tg:Filter(Card.IsLocation,nil,LOCATION_EXTRA+LOCATION_GRAVE):Filter(aux.fus_mat_hack_exmat_filter,nil):GetFirst()
			if tc then
				local te=tc:IsHasEffect(EFFECT_EXTRA_FUSION_MATERIAL,tc:GetControler())
				te:UseCountLimit(tc:GetControler())
			end
			local rg=tg:Filter(Card.IsLocation,nil,LOCATION_GRAVE)
			tg:Sub(rg)
			local ct1=_SendtoGrave(tg,reason)
			-- 将位于墓地的融合素材以表侧除外代替送墓，并累加操作成功数量
			local ct2=Duel.Remove(rg,POS_FACEUP,reason)
			return ct1+ct2
		end
	end
end
-- 发动代价辅助函数：在卡片发动时注册本回合有效的誓约标识，用于①效果判定“这张卡发动的回合”
function s.reg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	e:GetHandler():RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,EFFECT_FLAG_OATH,1)
end
-- ①效果发动条件：检查这张卡是否带有发动回合的标识
function s.tgcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetFlagEffect(id)~=0
end
-- ①效果过滤条件：卡名含有「月光」(0xdf)、是怪兽且可以被送去墓地
function s.tgfilter(c)
	return c:IsSetCard(0xdf) and c:IsType(TYPE_MONSTER) and c:IsAbleToGrave()
end
-- ①效果对象检测与信息登记：确认卡组存在符合条件的「月光」怪兽并登记送墓操作信息
function s.tgtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检测：检查自己卡组是否存在至少1只可送去墓地的「月光」怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(s.tgfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 登记本次连锁将从自己卡组把1张卡送去墓地的操作信息
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_DECK)
end
-- ①效果处理：从自己卡组选1只「月光」怪兽送去墓地
function s.tgop(e,tp,eg,ep,ev,re,r,rp)
	-- 提示玩家选择要送去墓地的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让玩家从自己卡组选择1只满足条件的「月光」怪兽
	local g=Duel.SelectMatchingCard(tp,s.tgfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将选择的「月光」怪兽以效果原因送去墓地
		Duel.SendtoGrave(g,REASON_EFFECT)
	end
end
-- ②效果触发过滤：表侧表示、「月光」(0xdf)、以融合召唤方式由自己特殊召唤成功的融合怪兽
function s.cfilter(c,tp)
	return c:IsFaceup() and c:IsSetCard(0xdf) and c:IsSummonType(SUMMON_TYPE_FUSION) and c:IsSummonPlayer(tp)
		and c:IsAllTypes(TYPE_FUSION+TYPE_MONSTER)
end
-- ②效果发动条件：检查本次特殊召唤成功的怪兽组中是否存在满足s.cfilter的怪兽
function s.thcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.cfilter,1,nil,tp)
end
-- ②效果回收过滤：表侧表示（墓地或表侧除外）、卡号为「融合」(24094653)且可以加入手卡
function s.thfilter(c)
	return c:IsFaceupEx() and c:IsCode(24094653) and c:IsAbleToHand()
end
-- ②效果对象检测与信息登记：确认墓地或除外状态存在可回收的「融合」并登记加入手卡的操作信息
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检测：检查自己的墓地·除外状态是否存在至少1张满足条件的「融合」
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil) end
	-- 登记本次连锁将从自己墓地·除外状态把1张卡加入手卡的操作信息
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_GRAVE+LOCATION_REMOVED)
end
-- ②效果处理：回收1张「融合」加入手卡并向对方确认，那之后可选丢弃1张手卡并适用墓地除外作为融合素材的效果（注：e1存在SetValue覆盖与缺失SetCountLimit缺陷）
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 提示玩家选择要加入手卡的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 经王家长眠之谷过滤后，从自己的墓地·除外状态选择1张「融合」
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.thfilter),tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,nil)
	local tc=g:GetFirst()
	-- 将选择的「融合」以效果原因加入手卡，并确认其实际进入手卡
	if tc and Duel.SendtoHand(tc,nil,REASON_EFFECT)~=0 and tc:IsLocation(LOCATION_HAND) then
		-- 将加入手卡的「融合」给对方确认
		Duel.ConfirmCards(1-tp,g)
		-- 获取自己手卡中所有可因效果被丢弃的卡片组
		local sg=Duel.GetMatchingGroup(Card.IsDiscardable,tp,LOCATION_HAND,0,nil,REASON_EFFECT+REASON_DISCARD)
		-- 若存在可丢弃的手卡，询问玩家是否选择丢弃1张手卡
		if sg:GetCount()>0 and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then  --"是否丢弃手卡？"
			-- 中断当前效果处理（那之后），使丢弃手卡与回收「融合」视为不同时处理
			Duel.BreakEffect()
			-- 提示玩家选择要丢弃的手卡
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISCARD)  --"请选择要丢弃的手牌"
			local dg=sg:Select(tp,1,1,nil)
			-- 洗切自己手卡以重置手卡状态
			Duel.ShuffleHand(tp)
			-- 将选择的手卡以效果及丢弃原因送去墓地
			Duel.SendtoGrave(dg,REASON_EFFECT+REASON_DISCARD)
			-- 那之后，可以选自己1张手卡丢弃。那个场合，这个回合，自己把「月光」怪兽融合召唤的场合只有1次，也能把自己墓地的怪兽除外作为融合素材。（注：第122行e1:SetValue(1)覆盖了s.mtval导致不限「月光」，且缺SetCountLimit(1)导致无法限制1次）
			local e1=Effect.CreateEffect(e:GetHandler())
			e1:SetDescription(aux.Stringid(id,3))  --"「月光舞蹈会」效果适用中"
			e1:SetType(EFFECT_TYPE_FIELD)
			e1:SetCode(EFFECT_EXTRA_FUSION_MATERIAL)
			e1:SetTargetRange(LOCATION_GRAVE,0)
			e1:SetTarget(s.mttg)
			e1:SetValue(s.mtval)
			-- 【脚本缺陷(YGO323)】第121行已设置e1:SetValue(s.mtval)用于限定仅「月光」融合怪兽可适用，此处再次调用e1:SetValue(1)在ocgcore(libeffect.cpp:327-340)中会直接释放并覆盖前值，导致s.mtval失效变成任意怪兽均可适用；应删去此行，并补上e1:SetCountLimit(1)以实现“只有1次”
			e1:SetValue(1)
			e1:SetReset(RESET_PHASE+PHASE_END)
			-- 将这个回合内允许墓地怪兽作为融合素材除外的场地永续效果注册给发动玩家（注：未设置SetCountLimit(1)，effect::dec_count无EFFECT_FLAG_COUNT_LIMIT时会直接返回，无法落实“只有1次”）
			Duel.RegisterEffect(e1,tp)
		end
	end
end
-- 额外融合素材目标过滤：仅限墓地中可以被除外的怪兽卡
function s.mttg(e,c)
	return c:IsType(TYPE_MONSTER) and c:IsAbleToRemove()
end
-- 额外融合素材适用值函数：原意是仅当融合召唤「月光」(0xdf)怪兽时适用（注：已被第122行e1:SetValue(1)直接覆盖而成为死代码）
function s.mtval(e,c)
	if not c then return true end
	return c:IsSetCard(0xdf)
end
