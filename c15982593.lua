--騎士皇レガーティア
-- 效果：
-- 调整＋调整以外的怪兽1只以上
-- 这个卡名的①③的效果1回合各能使用1次。
-- ①：这张卡特殊召唤的场合才能发动。自己抽1张。那之后，可以把对方场上1只攻击力最高的怪兽破坏。
-- ②：攻击力2000以下的自己怪兽不会被战斗破坏。
-- ③：自己·对方的结束阶段才能发动。从自己的手卡·墓地把同调怪兽以外的1只「百夫长骑士」怪兽当作永续陷阱卡使用在自己的魔法与陷阱区域表侧表示放置。
local s,id,o=GetID()
-- 注册卡片的同调召唤手续、苏生限制以及①②③三个效果
function s.initial_effect(c)
	-- 定义同调召唤素材条件：调整1只＋调整以外的怪兽1只以上
	aux.AddSynchroProcedure(c,nil,aux.NonTuner(nil),1)
	c:EnableReviveLimit()
	-- ①：这张卡特殊召唤的场合才能发动。自己抽1张。那之后，可以把对方场上1只攻击力最高的怪兽破坏。（存在真实缺陷：SetCategory误写为CATEGORY_SEARCH+CATEGORY_TOHAND，漏标了CATEGORY_DRAW与CATEGORY_DESTROY）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	-- 【真实脚本缺陷/YGO316】效果e1实际为抽1张并破坏对方攻击力最高的怪兽，并无从卡组检索操作；此处误将SetCategory写成CATEGORY_SEARCH+CATEGORY_TOHAND，既误标检索分类又漏标CATEGORY_DRAW和CATEGORY_DESTROY，可能导致灰流丽等检索连锁或星尘龙等破坏检测误判，应改为CATEGORY_DRAW+CATEGORY_DESTROY
	e1:SetCategory(CATEGORY_SEARCH+CATEGORY_TOHAND)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.ddtg)
	e1:SetOperation(s.ddop)
	c:RegisterEffect(e1)
	-- ②：攻击力2000以下的自己怪兽不会被战斗破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTargetRange(LOCATION_MZONE,0)
	e2:SetTarget(s.bdtg)
	e2:SetValue(1)
	c:RegisterEffect(e2)
	-- ③：自己·对方的结束阶段才能发动。从自己的手卡·墓地把同调怪兽以外的1只「百夫长骑士」怪兽当作永续陷阱卡使用在自己的魔法与陷阱区域表侧表示放置。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_PHASE+PHASE_END)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,id+o)
	e3:SetTarget(s.settg)
	e3:SetOperation(s.setop)
	c:RegisterEffect(e3)
end
-- ①效果的目标函数：检查能否抽1张卡并设置抽卡对象玩家、数量与操作信息
function s.ddtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己是否能够从卡组抽1张卡
	if chk==0 then return Duel.IsPlayerCanDraw(tp,1) end
	-- 将当前连锁的对象玩家设置为自己（tp）
	Duel.SetTargetPlayer(tp)
	-- 将当前连锁的对象参数（抽卡数量）设置为1
	Duel.SetTargetParam(1)
	-- 【关联真实缺陷/YGO316】设置当前连锁的操作信息为自己抽1张卡；此处CATEGORY_DRAW与效果e1的SetCategory（误写为CATEGORY_SEARCH+CATEGORY_TOHAND）不一致，需在e1的SetCategory中补上CATEGORY_DRAW
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
-- ①效果的处理函数：自己抽1张卡，抽卡成功后可选择破坏对方场上1只攻击力最高的表侧表示怪兽
function s.ddop(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁信息中获取对象玩家p和抽卡数量d
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 执行效果抽1张卡，若实际抽到卡且对方场上有表侧表示怪兽
	if Duel.Draw(p,d,REASON_EFFECT)>0 and Duel.IsExistingMatchingCard(Card.IsFaceup,tp,0,LOCATION_MZONE,1,nil)
		-- 询问玩家是否要将对方攻击力最高的怪兽破坏
		and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then  --"是否把对方攻击力最高的怪兽破坏？"
		-- 中断当前效果处理，使之后的破坏操作与抽卡视为不同时处理（会造成错时点）
		Duel.BreakEffect()
		-- 获取对方场上所有表侧表示的怪兽
		local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,0,LOCATION_MZONE,nil)
		local tg=g:GetMaxGroup(Card.GetAttack)
		if #tg>1 then
			-- 向自己发送选择要破坏的卡的提示信息
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
			local sg=tg:Select(tp,1,1,nil)
			-- 显示选中的攻击力最高怪兽的选中动画
			Duel.HintSelection(sg)
			-- 【真实脚本缺陷/YGO402】破坏选中的对方攻击力最高怪兽；但效果e1的SetCategory未包含CATEGORY_DESTROY，属于漏标分类缺陷，可能导致依赖SetCategory判定破坏效果的连锁/检测失效
			Duel.Destroy(sg,REASON_EFFECT)
		-- 否则若攻击力最高的怪兽仅有1只，则直接将其破坏（同样受e1漏标CATEGORY_DESTROY的影响）
		else Duel.Destroy(tg,REASON_EFFECT) end
	end
end
-- ②效果的适用目标过滤：自己场上表侧表示且攻击力2000以下的怪兽
function s.bdtg(e,c)
	return c:IsFaceup() and c:IsAttackBelow(2000)
end
-- ③效果的卡片过滤条件：同调怪兽以外的「百夫长骑士」怪兽且未被禁止放置
function s.filter(c)
	return c:IsSetCard(0x1a2) and c:IsType(TYPE_MONSTER) and not c:IsForbidden() and not c:IsType(TYPE_SYNCHRO)
end
-- ③效果的目标函数：检查手卡·墓地是否有符合条件的「百夫长骑士」怪兽以及自己魔陷区是否有空位
function s.settg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己手卡或墓地是否存在至少1张满足条件的「百夫长骑士」怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_GRAVE+LOCATION_HAND,0,1,nil)
		-- 检查自己的魔法与陷阱区域是否还有空位
		and Duel.GetLocationCount(tp,LOCATION_SZONE)>0 end
end
-- ③效果的处理函数：从自己手卡·墓地选1只符合条件的「百夫长骑士」怪兽作为永续陷阱卡表侧表示放置到自己魔陷区
function s.setop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 处理时再次检查自己魔法与陷阱区域是否还有空位，没有则结束处理
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
	-- 向自己发送选择要放置到场上的卡的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)  --"请选择要放置到场上的卡"
	-- 受王家长眠之谷效果限制，从自己手卡·墓地选择1张满足条件的「百夫长骑士」怪兽
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.filter),tp,LOCATION_GRAVE+LOCATION_HAND,0,1,1,nil)
	local tc=g:GetFirst()
	if tc then
		-- 将该怪兽表侧表示移动到自己的魔法与陷阱区域
		Duel.MoveToField(tc,tp,tp,LOCATION_SZONE,POS_FACEUP,true)
		-- 当作永续陷阱卡使用在自己的魔法与陷阱区域表侧表示放置（赋予不可无效且离场/里侧时重置的永续陷阱类型变更效果）
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetCode(EFFECT_CHANGE_TYPE)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET)
		e1:SetValue(TYPE_TRAP+TYPE_CONTINUOUS)
		tc:RegisterEffect(e1)
	end
end
