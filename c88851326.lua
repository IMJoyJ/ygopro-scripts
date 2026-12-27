--熱き決闘者たち
-- 效果：
-- ①：自己怪兽的攻击宣言时，以对方场上1张魔法·陷阱卡为对象才能发动。那次攻击无效，作为对象的卡破坏。
-- ②：只要这张卡在魔法与陷阱区域存在，双方1回合只能有1张魔法·陷阱卡从手卡盖放，从额外卡组特殊召唤的怪兽在那个回合不能攻击。
-- ③：自己抽卡阶段的抽卡前才能发动。作为这个回合进行通常抽卡的代替，选自己墓地1只怪兽加入手卡。
function c88851326.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- ①：自己怪兽的攻击宣言时，以对方场上1张魔法·陷阱卡为对象才能发动。那次攻击无效，作为对象的卡破坏。（【脚本缺陷 YGO402】e2 完全未调用 SetCategory，漏掉了 CATEGORY_DESTROY，应补充 e2:SetCategory(CATEGORY_DESTROY)）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(88851326,0))
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCode(EVENT_ATTACK_ANNOUNCE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCondition(c88851326.atkcon)
	e2:SetTarget(c88851326.atktg)
	e2:SetOperation(c88851326.atkop)
	c:RegisterEffect(e2)
	-- ②：只要这张卡在魔法与陷阱区域存在，双方1回合只能有1张魔法·陷阱卡从手卡盖放（限制自己玩家在已从手卡盖放过1张魔陷后不能再盖放；e4 为对方侧镜像克隆）
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e3:SetCode(EFFECT_CANNOT_SSET)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCondition(c88851326.setcon1)
	e3:SetTarget(c88851326.settg)
	e3:SetTargetRange(1,0)
	c:RegisterEffect(e3)
	local e4=e3:Clone()
	e4:SetTargetRange(0,1)
	e4:SetCondition(c88851326.setcon2)
	c:RegisterEffect(e4)
	-- ②：从额外卡组特殊召唤的怪兽在那个回合不能攻击。
	local e5=Effect.CreateEffect(c)
	e5:SetType(EFFECT_TYPE_FIELD)
	e5:SetCode(EFFECT_CANNOT_ATTACK)
	e5:SetRange(LOCATION_SZONE)
	e5:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
	e5:SetTarget(c88851326.attg)
	c:RegisterEffect(e5)
	-- ③：自己抽卡阶段的抽卡前才能发动。作为这个回合进行通常抽卡的代替，选自己墓地1只怪兽加入手卡。
	local e6=Effect.CreateEffect(c)
	e6:SetDescription(aux.Stringid(88851326,1))
	e6:SetCategory(CATEGORY_TOHAND)
	e6:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e6:SetCode(EVENT_PREDRAW)
	e6:SetRange(LOCATION_SZONE)
	e6:SetCondition(c88851326.thcon)
	e6:SetTarget(c88851326.thtg)
	e6:SetOperation(c88851326.thop)
	c:RegisterEffect(e6)
	if not c88851326.global_check then
		c88851326.global_check=true
		-- 注册全局监听效果 ge1：在决斗中监听所有魔陷盖放事件（EVENT_SSET），若是从手卡盖放的则给盖放玩家注册本回合结束重置的标识，用以实现双方每回合只能从手卡盖放1张魔陷的计数限制
		local ge1=Effect.CreateEffect(c)
		ge1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		ge1:SetCode(EVENT_SSET)
		ge1:SetOperation(c88851326.checkop)
		-- 将全局监听效果 ge1 注册到决斗环境（玩家0）
		Duel.RegisterEffect(ge1,0)
	end
end
-- 全局监听处理函数：检查本事件盖放的卡中是否存在之前位置为手卡的卡，若是则给盖放玩家 rp 注册回合限制标记
function c88851326.checkop(e,tp,eg,ep,ev,re,r,rp)
	if eg:IsExists(Card.IsPreviousLocation,1,nil,LOCATION_HAND) then
		-- 为盖放玩家 rp 注册标记 88851326（在结束阶段重置），用于判定该玩家本回合是否已从手卡盖放过魔陷
		Duel.RegisterFlagEffect(rp,88851326,RESET_PHASE+PHASE_END,0,1)
	end
end
-- 效果①的发动条件函数：仅在自己回合怪兽攻击宣言时才能发动
function c88851326.atkcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前回合玩家是否为自己（tp）
	return Duel.GetTurnPlayer()==tp
end
-- 效果①的目标过滤函数：筛选魔法卡或陷阱卡
function c88851326.atkfilter(c)
	return c:IsType(TYPE_SPELL+TYPE_TRAP)
end
-- 效果①的目标函数：检查对方场上是否存在可作为对象的魔法·陷阱卡，选择1张并登记破坏操作信息
function c88851326.atktg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsOnField() and chkc:IsControler(1-tp) and c88851326.atkfilter(chkc) end
	-- 检查对方场上是否存在至少1张可作为对象的魔法·陷阱卡
	if chk==0 then return Duel.IsExistingTarget(c88851326.atkfilter,tp,0,LOCATION_ONFIELD,1,nil) end
	-- 向玩家显示选择提示：请选择要破坏的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让玩家选择对方场上1张魔法·陷阱卡作为效果对象
	local g=Duel.SelectTarget(tp,c88851326.atkfilter,tp,0,LOCATION_ONFIELD,1,1,nil)
	-- 登记操作信息：即将破坏所选中的对象卡
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
end
-- 效果①的处理函数：无效此次攻击，若成功且对象卡仍与效果保持联系，则破坏对象卡
function c88851326.atkop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的对方魔法·陷阱卡对象
	local tc=Duel.GetFirstTarget()
	-- 尝试无效此次攻击，若无效成功且对象卡仍与效果保持联系
	if Duel.NegateAttack() and tc:IsRelateToEffect(e) then
		-- 【真实缺陷 / YGO402】此处调用 Duel.Destroy(tc,REASON_EFFECT) 以效果破坏对象卡，且 atktg（第77行）也调用了 Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)，但第12-21行的 e2 完全未调用 e2:SetCategory(CATEGORY_DESTROY)。影响：依赖 e:IsHasCategory(CATEGORY_DESTROY) 检测破坏效果的卡片效果或AI判定将无法识别 e2 含有破坏操作。正确写法：在 e2 初始化时补上 e2:SetCategory(CATEGORY_DESTROY)。
		Duel.Destroy(tc,REASON_EFFECT)
	end
end
-- 自己侧盖放限制条件函数：检查自己本回合是否已从手卡盖放过魔陷
function c88851326.setcon1(e)
	-- 检查此卡控制者（e:GetHandlerPlayer()）的标记 88851326 数量是否大于0
	return Duel.GetFlagEffect(e:GetHandlerPlayer(),88851326)>0
end
-- 对方侧盖放限制条件函数：检查对方本回合是否已从手卡盖放过魔陷
function c88851326.setcon2(e)
	-- 检查对方玩家（1-e:GetHandlerPlayer()）的标记 88851326 数量是否大于0
	return Duel.GetFlagEffect(1-e:GetHandlerPlayer(),88851326)>0
end
-- 盖放限制过滤函数：限制的对象为手卡中的卡
function c88851326.settg(e,c)
	return c:IsLocation(LOCATION_HAND)
end
-- 攻击限制过滤函数：限制在特殊召唤的当前回合且从额外卡组出场的怪兽
function c88851326.attg(e,c)
	return c:IsStatus(STATUS_SPSUMMON_TURN) and c:IsSummonLocation(LOCATION_EXTRA)
end
-- 效果③的发动条件函数：仅在自己回合抽卡阶段通常抽卡前才能发动
function c88851326.thcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前回合玩家是否为自己（tp）
	return tp==Duel.GetTurnPlayer()
end
-- 效果③的过滤函数：筛选墓地中可以加入手卡的怪兽卡
function c88851326.thfilter(c)
	return c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
end
-- 效果③的目标函数：检查自己当前能否进行通常抽卡且墓地有可回收怪兽，并登记回手卡操作信息
function c88851326.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查玩家 tp 本回合能否进行通常抽卡，且自己墓地是否存在至少1只可加入手卡的怪兽
	if chk==0 then return aux.IsPlayerCanNormalDraw(tp) and Duel.IsExistingMatchingCard(c88851326.thfilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 登记操作信息：即将从自己墓地将1张卡加入手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_GRAVE)
end
-- 效果③的处理函数：确认仍能进行通常抽卡后放弃本回合通常抽卡，从自己墓地选1只怪兽展示并加入手卡
function c88851326.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 处理时再次检查玩家 tp 当前是否仍能进行通常抽卡，否则中断处理
	if not aux.IsPlayerCanNormalDraw(tp) then return end
	-- 让玩家 tp 放弃本回合的通常抽卡（将抽卡数设为0并注册代替限制标记）
	aux.GiveUpNormalDraw(e,tp)
	-- 向玩家显示选择提示：请选择要加入手牌的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让玩家从自己墓地选择1只可加入手卡的怪兽
	local g=Duel.SelectMatchingCard(tp,c88851326.thfilter,tp,LOCATION_GRAVE,0,1,1,nil)
	if g:GetCount()>0 then
		-- 向双方显示所选卡片的对象提示动画
		Duel.HintSelection(g)
		-- 将选中的怪兽以效果原因加入手卡
		Duel.SendtoHand(g,nil,REASON_EFFECT)
	end
end
