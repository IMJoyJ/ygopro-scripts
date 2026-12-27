--黒き混沌の魔術師ブラック・カオス
-- 效果：
-- 「光与暗的仪式」降临
-- 这个卡名的①③的效果1回合各能使用1次。
-- ①：这张卡特殊召唤的场合才能发动。从自己墓地把1张魔法卡加入手卡。
-- ②：只要这张卡在怪兽区域存在，自己场上的魔法·陷阱卡不会被对方的效果破坏，不能用对方的效果除外，这张卡不受除以这张卡为对象的效果以外的对方发动的效果影响。
-- ③：以对方场上1张卡为对象才能发动。那张卡里侧除外。
local s,id,o=GetID()
-- 卡片初始化函数：记载仪式魔法卡名「光与暗的仪式」、添加苏生限制，并注册①回收魔法、②魔陷防效破/防对方效果除外/自身非取对象抗性、③里侧除外等全部效果
function s.initial_effect(c)
	-- 记载关联卡「光与暗的仪式」（33599853）的卡名（对应「「光与暗的仪式」降临」）
	aux.AddCodeList(c,33599853)
	c:EnableReviveLimit()
	-- ①：这张卡特殊召唤的场合才能发动。从自己墓地把1张魔法卡加入手卡。（这个卡名的①③的效果1回合各能使用1次。）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"回收魔法"
	e1:SetCategory(CATEGORY_TOHAND)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.thtg)
	e1:SetOperation(s.thop)
	c:RegisterEffect(e1)
	-- ②：只要这张卡在怪兽区域存在，自己场上的魔法·陷阱卡不会被对方的效果破坏
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	e2:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTargetRange(LOCATION_ONFIELD,0)
	-- 限定受保护对象为魔法·陷阱卡（含里侧表示，配合EFFECT_FLAG_SET_AVAILABLE）
	e2:SetTarget(aux.TargetBoolFunction(Card.IsType,TYPE_SPELL+TYPE_TRAP))
	-- 使用aux.indoval（内部判定rp==1-e:GetHandlerPlayer()）限定仅免疫对方的效果破坏
	e2:SetValue(aux.indoval)
	c:RegisterEffect(e2)
	-- 不能用对方的效果除外（由e3通过EFFECT_CANNOT_REMOVE结合s.rmlimit实现，s.rmlimit内部已正确使用rp==1-tp）
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetCode(EFFECT_CANNOT_REMOVE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e3:SetTargetRange(1,1)
	e3:SetTarget(s.rmlimit)
	c:RegisterEffect(e3)
	-- 这张卡不受除以这张卡为对象的效果以外的对方发动的效果影响。
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_SINGLE)
	e4:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCode(EFFECT_IMMUNE_EFFECT)
	e4:SetValue(s.efilter)
	c:RegisterEffect(e4)
	-- ③：以对方场上1张卡为对象才能发动。那张卡里侧除外。（这个卡名的①③的效果1回合各能使用1次。）
	local e5=Effect.CreateEffect(c)
	e5:SetDescription(aux.Stringid(id,1))  --"里侧除外"
	e5:SetCategory(CATEGORY_REMOVE)
	e5:SetType(EFFECT_TYPE_IGNITION)
	e5:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e5:SetRange(LOCATION_MZONE)
	e5:SetCountLimit(1,id+o)
	e5:SetTarget(s.rmtg)
	e5:SetOperation(s.rmop)
	c:RegisterEffect(e5)
end
-- 未被引用的死代码函数s.rmval（疑似重构残留：当前脚本e3实际绑定的是s.rmlimit而非本函数；且本函数参数签名(e,re,r,rp)与ocgcore field.cpp:3421-3431调用EFFECT_CANNOT_REMOVE时传入的(e,c,rp,r,re)不匹配，第58行还存在YGO104警告）
function s.rmval(e,re,r,rp)
	-- 【代码异味+YGO104（死代码）】此行所在函数s.rmval在整个脚本中未被任何效果注册引用，不影响当前实际运行（实际生效的e3绑定s.rmlimit且已正确写rp==1-tp）。但就代码本身而言，使用rp~=e:GetHandlerPlayer()在rp为PLAYER_NONE时也会误判为对方，且函数参数签名与EFFECT_CANNOT_REMOVE回调要求不符；建议直接删除死代码s.rmval（若复用则应改为rp==1-e:GetHandlerPlayer()并修正参数）
	return rp~=e:GetHandlerPlayer()
end
-- 定义①效果的target函数：检查自己墓地是否存在魔法卡并设置回收操作信息
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		-- 发动条件检查：确认自己墓地是否存在至少1张魔法卡
		return Duel.IsExistingMatchingCard(Card.IsType,tp,LOCATION_GRAVE,0,1,nil,TYPE_SPELL)
	end
	-- 设置操作信息：告知引擎预计从自己墓地将1张卡加入手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_GRAVE)
end
-- 定义①效果的op函数：在王家长眠之谷过滤下选择自己墓地1张魔法卡加入手卡并给对方确认
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 发送提示信息，引导玩家选择要加入手牌的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 配合aux.NecroValleyFilter过滤，让玩家从自己墓地选择1张受影响允许回收的魔法卡
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(Card.IsType),tp,LOCATION_GRAVE,0,1,1,nil,TYPE_SPELL)
	if #g>0 then
		-- 将选中的魔法卡按效果原因加入手卡
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 向对方玩家确认所加入手卡的卡片
		Duel.ConfirmCards(1-tp,g)
	end
end
-- 定义②中「不能用对方的效果除外」的实际限制函数s.rmlimit：拦截对方玩家(rp==1-tp)以非重定向效果原因除外己方场上魔陷
function s.rmlimit(e,c,rp,r,re)
	local tp=e:GetHandlerPlayer()
	return c:IsControler(tp) and c:IsOnField() and c:IsType(TYPE_SPELL+TYPE_TRAP)
		and r&REASON_EFFECT~=0 and r&REASON_REDIRECT==0 and rp==1-tp
end
-- 定义②中「不受除以自身为对象的效果以外的对方发动的效果影响」的免疫过滤函数s.efilter：忽略己方与非发动效果；对不取对象或未取自身为对象的对方发动效果返回true表示免疫
function s.efilter(e,te)
	if te:GetOwnerPlayer()==e:GetHandlerPlayer() or not te:IsActivated() then return false end
	if not te:IsHasProperty(EFFECT_FLAG_CARD_TARGET) then return true end
	-- 获取当前连锁的对象卡片组，用于判定自身是否被选为对象
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
	return not g or not g:IsContains(e:GetHandler())
end
-- 定义③效果的target函数：检查并选择对方场上1张可被里侧除外的卡作为对象
function s.rmtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsOnField() and chkc:IsControler(1-tp) and chkc:IsAbleToRemove(tp,POS_FACEDOWN) end
	-- 发动条件检查：确认对方场上是否存在至少1张可被发动者tp里侧除外的卡
	if chk==0 then return Duel.IsExistingTarget(Card.IsAbleToRemove,tp,0,LOCATION_ONFIELD,1,nil,tp,POS_FACEDOWN) end
	-- 发送提示信息，引导玩家选择要除外的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让玩家选择对方场上1张可被里侧除外的卡作为连锁对象
	local g=Duel.SelectTarget(tp,Card.IsAbleToRemove,tp,0,LOCATION_ONFIELD,1,1,nil,tp,POS_FACEDOWN)
	-- 设置操作信息：告知引擎预计除外对象卡g中的1张卡
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,1,0,0)
end
-- 定义③效果的处理函数：若对象仍与当前连锁保持关联且在场上，将其里侧除外
function s.rmop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取连锁对象卡tc
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToChain() and tc:IsOnField() then
		-- 将目标卡tc以里侧表示按效果原因除外
		Duel.Remove(tc,POS_FACEDOWN,REASON_EFFECT)
	end
end
