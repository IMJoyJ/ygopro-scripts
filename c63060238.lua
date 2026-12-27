--E・HERO ブレイズマン
-- 效果：
-- 这个卡名的①②的效果1回合只能有1次使用其中任意1个。
-- ①：这张卡召唤·特殊召唤成功的场合才能发动。从卡组把1张「融合」加入手卡。
-- ②：自己主要阶段才能发动。从卡组把「元素英雄 烈焰侠」以外的1只「元素英雄」怪兽送去墓地。这张卡直到回合结束时变成和这个效果送去墓地的怪兽相同属性·攻击力·守备力。这个效果的发动后，直到回合结束时自己不是融合怪兽不能特殊召唤。
function c63060238.initial_effect(c)
	-- 这个卡名的①②的效果1回合只能有1次使用其中任意1个。①：这张卡召唤·特殊召唤成功的场合才能发动。从卡组把1张「融合」加入手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(63060238,0))  --"卡组检索"
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,63060238)
	e1:SetTarget(c63060238.thtg)
	e1:SetOperation(c63060238.thop)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e2)
	-- 这个卡名的①②的效果1回合只能有1次使用其中任意1个。②：自己主要阶段才能发动。从卡组把「元素英雄 烈焰侠」以外的1只「元素英雄」怪兽送去墓地。这张卡直到回合结束时变成和这个效果送去墓地的怪兽相同属性·攻击力·守备力。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(63060238,1))  --"送去墓地"
	e3:SetCategory(CATEGORY_TOGRAVE)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,63060238)
	e3:SetTarget(c63060238.tgtg)
	e3:SetOperation(c63060238.tgop)
	c:RegisterEffect(e3)
end
-- 过滤条件：卡号为 24094653（「融合」）且可以加入手卡
function c63060238.filter(c)
	return c:IsCode(24094653) and c:IsAbleToHand()
end
-- ①效果目标处理：检查卡组是否存在可加入手卡的「融合」，并登记检索操作信息
function c63060238.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前确认：检查自己卡组是否存在至少1张满足 filter 条件的「融合」
	if chk==0 then return Duel.IsExistingMatchingCard(c63060238.filter,tp,LOCATION_DECK,0,1,nil) end
	-- 设置连锁操作信息：预告将从自己卡组把1张卡加入手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- ①效果处理：从卡组选择1张「融合」加入手卡并给对方确认
function c63060238.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己发送选卡提示「请选择要加入手牌的卡」
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让自己在卡组中选择1张满足 filter 条件的「融合」
	local g=Duel.SelectMatchingCard(tp,c63060238.filter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 以效果原因（REASON_EFFECT）将选中的「融合」加入手卡
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 将加入手卡的卡展示给对方确认
		Duel.ConfirmCards(1-tp,g)
	end
end
-- 过滤条件：属于「元素英雄」字段（0x3008）的怪兽、卡名不是「元素英雄 烈焰侠」（63060238）且可以送去墓地
function c63060238.tgfilter(c)
	return c:IsSetCard(0x3008) and c:IsType(TYPE_MONSTER) and not c:IsCode(63060238) and c:IsAbleToGrave()
end
-- ②效果目标处理：检查卡组是否存在符合条件的「元素英雄」怪兽，并登记送墓操作信息
function c63060238.tgtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前确认：检查自己卡组是否存在至少1只满足 tgfilter 条件的「元素英雄」怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(c63060238.tgfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 设置连锁操作信息：预告将从自己卡组把1只怪兽送去墓地
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_DECK)
end
-- ②效果处理：从卡组选1只符合条件的「元素英雄」怪兽送墓，成功送墓且自身仍在场有联系时改变自身属性·攻·守至回合结束；并在 if 分支外无条件追加本回合仅能特召融合怪兽的誓约限制【真实缺陷：e1（及克隆的 e2/e3）误设 EFFECT_FLAG_CANNOT_DISABLE 且缺失 RESET_DISABLE，被无效时属性/攻/守未正确复原，违背官方 FAQ 13594 与 18191】
function c63060238.tgop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 向自己发送选卡提示「请选择要送去墓地的卡」
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让自己在卡组中选择1只满足 tgfilter 条件的「元素英雄」怪兽
	local g=Duel.SelectMatchingCard(tp,c63060238.tgfilter,tp,LOCATION_DECK,0,1,1,nil)
	local tc=g:GetFirst()
	-- 确认选中的怪兽存在、以效果原因成功送墓且实际进入了墓地（如受「大宇宙」等影响被除外则不触发属性·攻·守复制）
	if tc and Duel.SendtoGrave(tc,REASON_EFFECT)~=0 and tc:IsLocation(LOCATION_GRAVE)
		and c:IsRelateToEffect(e) then
		-- 这张卡直到回合结束时变成和这个效果送去墓地的怪兽相同属性·攻击力·守备力。【真实缺陷：第62行误设 EFFECT_FLAG_CANNOT_DISABLE 且第64行缺少 +RESET_DISABLE，克隆出的攻击力（e2）与守备力（e3）同样受影响，违背官方 FAQ 13594 与 18191】
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_CHANGE_ATTRIBUTE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetValue(tc:GetAttribute())
		-- [Info/YGO401 真实缺陷] 经核对元素英雄 烈焰侠官方 FAQ 13594 与通用裁定 FAQ 18191，确认是真实脚本缺陷：烈焰侠通过②改变自身属性·攻击力·守备力后，若受到「技能抽取」等效果使其怪兽效果被无效，其属性·攻击力·守备力全部应恢复为原本数值（炎/1200/1800），且无效结束后也不再恢复。脚本中第62行 e1 设置了 EFFECT_FLAG_CANNOT_DISABLE 且本行 SetReset 缺少 +RESET_DISABLE，同时 e2（EFFECT_SET_ATTACK_FINAL）与 e3（EFFECT_SET_DEFENSE_FINAL）均由 e1:Clone() 复制，导致三者（属性/攻/守）在效果被无效时均错误保留。正确做法是移除第62行的 EFFECT_FLAG_CANNOT_DISABLE，并将本行改为 e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE+RESET_PHASE+PHASE_END)。
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		c:RegisterEffect(e1)
		local e2=e1:Clone()
		e2:SetCode(EFFECT_SET_ATTACK_FINAL)
		e2:SetValue(tc:GetAttack())
		c:RegisterEffect(e2)
		local e3=e1:Clone()
		e3:SetCode(EFFECT_SET_DEFENSE_FINAL)
		e3:SetValue(tc:GetDefense())
		c:RegisterEffect(e3)
	end
	-- 这个效果的发动后，直到回合结束时自己不是融合怪兽不能特殊召唤。
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_FIELD)
	e4:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e4:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e4:SetTargetRange(1,0)
	e4:SetTarget(c63060238.splimit)
	e4:SetReset(RESET_PHASE+PHASE_END)
	-- 将「直到回合结束时不是融合怪兽不能特殊召唤」的玩家场地限制注册给 tp（位于送墓成功分支之外，符合官方 FAQ 13398，即使未成功送墓或自身离场仍会适用）
	Duel.RegisterEffect(e4,tp)
	-- 这个效果的发动后，直到回合结束时自己不是融合怪兽不能特殊召唤。（通过注册以自身卡号 63060238 为 code 的玩家标记效果供其他脚本检测该限制已适用）
	local e5=Effect.CreateEffect(c)
	e5:SetType(EFFECT_TYPE_FIELD)
	e5:SetCode(63060238)
	e5:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e5:SetTargetRange(1,0)
	e5:SetReset(RESET_PHASE+PHASE_END)
	-- 向 tp 注册持续至回合结束、code 为 63060238 的玩家标记效果，供其他卡片脚本判定本回合是否已适用烈焰侠②的融合自肃
	Duel.RegisterEffect(e5,tp)
end
-- 特殊召唤限制条件：阻止特殊召唤原本卡片类型不包含融合（TYPE_FUSION）的怪兽
function c63060238.splimit(e,c,tp,sumtp,sumpos)
	return c:GetOriginalType()&TYPE_FUSION~=TYPE_FUSION
end
