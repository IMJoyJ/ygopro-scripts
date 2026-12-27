--猛毒マムシ
-- 效果：
-- 这个卡名的③的效果1回合只能使用1次。
-- ①：把手卡的这张卡给对方观看才能发动。这张卡特殊召唤。对方场上没有怪兽存在的场合，作为代替在对方场上守备表示特殊召唤。
-- ②：自己准备阶段发动。自己受到500伤害。
-- ③：这张卡被除外的场合或者被效果送去墓地的场合，以对方场上1张里侧表示的魔法·陷阱卡为对象才能发动（不能对应这个发动把作为对象的卡发动）。那张卡破坏。
local s,id,o=GetID()
-- 初始化卡片效果：注册①的手卡起动特召效果、②的自己准备阶段必发自伤效果，以及③的除外/效果送墓破坏后场效果（e3与克隆的e4）
function s.initial_effect(c)
	-- ①：把手卡的这张卡给对方观看才能发动。这张卡特殊召唤。对方场上没有怪兽存在的场合，作为代替在对方场上守备表示特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCost(s.spcost)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- ②：自己准备阶段发动。自己受到500伤害。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"伤害效果"
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e2:SetCategory(CATEGORY_DAMAGE)
	e2:SetCode(EVENT_PHASE+PHASE_STANDBY)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1)
	e2:SetCondition(s.damcon)
	e2:SetTarget(s.damtg)
	e2:SetOperation(s.damop)
	c:RegisterEffect(e2)
	-- 这个卡名的③的效果1回合只能使用1次。③：这张卡被除外的场合或者被效果送去墓地的场合，以对方场上1张里侧表示的魔法·陷阱卡为对象才能发动（不能对应这个发动把作为对象的卡发动）。那张卡破坏。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))  --"破坏效果"
	e3:SetCategory(CATEGORY_DESTROY)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	-- 【真实脚本缺陷/YGO301】卡文③明确要求「以对方场上1张里侧表示的魔法·陷阱卡为对象才能发动」，且s.destg调用了IsExistingTarget/SelectTarget并写了chkc校验，但此处SetProperty仅设置了EFFECT_FLAG_DELAY而漏掉了EFFECT_FLAG_CARD_TARGET（e4通过e3:Clone()也会继承此缺陷）；在ocgcore中这会导致该效果不被视为取对象效果，「不会成为效果的对象」抗性与对象转移效果均会失效，应改为e3:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCode(EVENT_REMOVE)
	e3:SetCountLimit(1,id)
	e3:SetTarget(s.destg)
	e3:SetOperation(s.desop)
	c:RegisterEffect(e3)
	local e4=e3:Clone()
	e4:SetCondition(s.descon)
	e4:SetCode(EVENT_TO_GRAVE)
	c:RegisterEffect(e4)
end
-- 发动代价检查函数：确认手卡中的这张卡当前不是已公开状态
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return not e:GetHandler():IsPublic() end
end
-- ①效果目标函数：根据对方场上是否有怪兽决定特殊召唤到自己还是对方场上及对应表示形式，并检查空位与特召合法性
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local sp=tp
	local pos=POS_FACEUP
	-- 检查对方怪兽区域是否没有怪兽存在
	if not Duel.IsExistingMatchingCard(aux.TRUE,tp,0,LOCATION_MZONE,1,nil) then
		sp=1-tp
		pos=POS_FACEUP_DEFENSE
	end
	-- 检查目标玩家的怪兽区域是否有空位
	if chk==0 then return Duel.GetLocationCount(sp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false,pos,sp) end
	-- 设置当前连锁的操作信息：将这张卡特殊召唤
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- ①效果处理函数：处理时再次判定对方场上是否有怪兽，决定在自己场上表侧或对方场上表侧守备表示特殊召唤这张卡
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local sp=tp
	local pos=POS_FACEUP
	-- 效果处理时重新检查对方怪兽区域是否没有怪兽存在，若无则改为在对方场上守备表示特殊召唤
	if not Duel.IsExistingMatchingCard(aux.TRUE,tp,0,LOCATION_MZONE,1,nil) then
		sp=1-tp
		pos=POS_FACEUP_DEFENSE
	end
	if c:IsRelateToChain() then
		-- 将这张卡特殊召唤到判定好的玩家sp场上并采用对应表示形式pos
		Duel.SpecialSummon(c,0,tp,sp,false,false,pos)
	end
end
-- ②效果发动条件函数：判断是否处于自己的准备阶段
function s.damcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前回合玩家是否为这张卡的控制者tp
	return Duel.GetTurnPlayer()==tp
end
-- ②效果目标函数：设置自己为伤害对象玩家、伤害数值为500并登记伤害操作信息
function s.damtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 将当前连锁的对象玩家设置为自己tp
	Duel.SetTargetPlayer(tp)
	-- 将当前连锁的对象参数设置为500点伤害
	Duel.SetTargetParam(500)
	-- 设置当前连锁的操作信息：给自己造成500点效果伤害
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,0,0,tp,500)
end
-- ②效果处理函数：获取目标玩家与伤害数值并结算效果伤害
function s.damop(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁信息中读取目标玩家p和伤害数值d
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 以效果伤害原因给予玩家p共计d点伤害
	Duel.Damage(p,d,REASON_EFFECT)
end
-- e4（送墓分支）的发动条件函数：确认这张卡是因效果原因被送去墓地
function s.descon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsReason(REASON_EFFECT)
end
-- ③效果过滤函数：筛选里侧表示的魔法·陷阱卡
function s.desfilter(c)
	return c:IsFacedown() and c:IsType(TYPE_SPELL+TYPE_TRAP)
end
-- ③效果目标函数：取对方场上1张里侧表示魔法·陷阱卡为对象，登记破坏信息并禁止该对象卡对应发动
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsOnField() and s.desfilter(chkc) and chkc:IsControler(1-tp) end
	-- 发动前检查：确认对方场上存在可成为对象的里侧表示魔法·陷阱卡
	if chk==0 then return Duel.IsExistingTarget(s.desfilter,tp,0,LOCATION_ONFIELD,1,e:GetHandler()) end
	-- 向自己弹出提示：请选择要破坏的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 取对方场上1张里侧表示的魔法·陷阱卡作为效果对象
	local g=Duel.SelectTarget(tp,s.desfilter,tp,0,LOCATION_ONFIELD,1,1,e:GetHandler())
	-- 设置当前连锁的操作信息：破坏所选的1张对象卡
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
	-- 设置连锁限制：禁止对方对应这个发动把作为对象的那张卡发动
	Duel.SetChainLimit(s.limit(g:GetFirst()))
end
-- 返回连锁限制闭包函数：若待连锁效果的发动源卡等于对象卡c则返回false禁止连锁
function s.limit(c)
	return  function (e,lp,tp)
				return e:GetHandler()~=c
			end
end
-- ③效果处理函数：若对象卡仍与当前连锁关联且仍在场上，则将其破坏
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的唯一对象卡
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToChain() and tc:IsOnField() then
		-- 以效果原因破坏目标里侧魔法·陷阱卡
		Duel.Destroy(tc,REASON_EFFECT)
	end
end
