--シンクロ・マテリアル
-- 效果：
-- 选择对方场上表侧表示存在的1只怪兽发动。这个回合自己同调召唤的场合，可以把选择的怪兽作为同调素材。这张卡发动的回合，自己不能进行战斗阶段。
function c14507213.initial_effect(c)
	-- 选择对方场上表侧表示存在的1只怪兽发动。这个回合自己同调召唤的场合，可以把选择的怪兽作为同调素材。这张卡发动的回合，自己不能进行战斗阶段。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCost(c14507213.cost)
	e1:SetTarget(c14507213.target)
	e1:SetOperation(c14507213.activate)
	c:RegisterEffect(e1)
end
-- 目标过滤函数：筛选表侧表示且可以成为同调素材的怪兽
function c14507213.filter(c)
	return c:IsFaceup() and c:IsCanBeSynchroMaterial()
end
-- 发动代价函数：检查本回合自己尚未进入过战斗阶段，并在发动时给自己施加本回合不能进入战斗阶段的誓约限制
function c14507213.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 判断本回合自己进入战斗阶段的次数是否为0（已进入过战斗阶段则不能发动）
	if chk==0 then return Duel.GetActivityCount(tp,ACTIVITY_BATTLE_PHASE)==0 end
	-- 这张卡发动的回合，自己不能进行战斗阶段。选择对方场上表侧表示存在的1只怪兽发动。这个回合自己同调召唤的场合，可以把选择的怪兽作为同调素材。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_BP)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e1:SetTargetRange(1,0)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 将“本回合不能进入战斗阶段”的誓约效果注册给发动玩家 tp
	Duel.RegisterEffect(e1,tp)
end
-- 效果对象校验与选择函数：检查对方怪兽区域是否存在表侧表示且可作同调素材的怪兽并选择1只为对象（注意：if chkc 校验缺少对方控制者限定）
function c14507213.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【真实脚本缺陷/YGO304】对象转移校验缺少 chkc:IsControler(1-tp) 限定，与卡文“选择对方场上表侧表示存在的1只怪兽”及同函数单侧 Duel.IsExistingTarget(...,0,LOCATION_MZONE,...) 矛盾；面对暗迁士等转移对象效果时，可能错误允许将对象转移到自己场上的表侧表示怪兽，应补上 chkc:IsControler(1-tp)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and c14507213.filter(chkc) end
	-- 判断对方怪兽区域是否存在至少1只表侧表示且可作同调素材的怪兽
	if chk==0 then return Duel.IsExistingTarget(c14507213.filter,tp,0,LOCATION_MZONE,1,nil) end
	-- 提示自己选择对方场上表侧表示的怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 从对方怪兽区域选择1只符合条件的怪兽作为对象
	Duel.SelectTarget(tp,c14507213.filter,tp,0,LOCATION_MZONE,1,1,nil)
end
-- 结算处理函数：获取对象怪兽，若仍与效果关联则为其赋予本回合可被自己当作同调素材的额外素材效果
function c14507213.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时选择的对方怪兽对象
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToEffect(e) then
		-- 这个回合自己同调召唤的场合，可以把选择的怪兽作为同调素材。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_EXTRA_SYNCHRO_MATERIAL)
		e1:SetOwnerPlayer(tp)
		e1:SetValue(c14507213.matval)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
	end
end
-- 额外同调素材适用玩家判定：仅当进行同调召唤的怪兽控制者与本效果的 OwnerPlayer（发动玩家）一致时生效
function c14507213.matval(e,c)
	return c:IsControler(e:GetOwnerPlayer())
end
