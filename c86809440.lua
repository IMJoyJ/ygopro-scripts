--ミミグル・ダンジョン
-- 效果：
-- 这个卡名的③的效果1回合只能使用1次。
-- ①：这个回合没有召唤·特殊召唤的自己场上的「迷拟宝箱鬼」怪兽的攻击力上升自身的原本守备力数值。
-- ②：双方各自只要自身场上有里侧表示怪兽存在，不能把怪兽召唤，不能用这个回合特殊召唤的怪兽攻击宣言。
-- ③：自己主要阶段才能发动。从自己的卡组·墓地把1只「迷拟宝箱鬼」怪兽加入手卡。
local s,id,o=GetID()
-- 注册场地魔法的发动空效果、②限制召唤与特召怪兽攻击的效果、③检索回收怪兽的起动效果、①提升攻击力的永续效果，以及记录本回合召唤·特召状态的全局检查效果
function s.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- ②：双方各自只要自身场上有里侧表示怪兽存在，不能把怪兽召唤，
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetRange(LOCATION_FZONE)
	e2:SetCode(EFFECT_CANNOT_SUMMON)
	e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e2:SetTargetRange(1,0)
	e2:SetCondition(s.effcon1)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetTargetRange(0,1)
	e3:SetCondition(s.effcon2)
	c:RegisterEffect(e3)
	-- 这个卡名的③的效果1回合只能使用1次。③：自己主要阶段才能发动。从自己的卡组·墓地把1只「迷拟宝箱鬼」怪兽加入手卡。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,0))  --"加入手卡"
	e4:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e4:SetType(EFFECT_TYPE_IGNITION)
	e4:SetRange(LOCATION_FZONE)
	e4:SetCountLimit(1,id)
	e4:SetTarget(s.thtg)
	e4:SetOperation(s.thop)
	c:RegisterEffect(e4)
	-- ①：这个回合没有召唤·特殊召唤的自己场上的「迷拟宝箱鬼」怪兽的攻击力上升自身的原本守备力数值。
	local e5=Effect.CreateEffect(c)
	e5:SetType(EFFECT_TYPE_FIELD)
	e5:SetCode(EFFECT_UPDATE_ATTACK)
	e5:SetRange(LOCATION_FZONE)
	e5:SetTargetRange(LOCATION_MZONE,0)
	e5:SetValue(s.atkval)
	e5:SetTarget(s.atktg)
	c:RegisterEffect(e5)
	-- 不能用这个回合特殊召唤的怪兽攻击宣言。
	local e6=Effect.CreateEffect(c)
	e6:SetType(EFFECT_TYPE_FIELD)
	e6:SetCode(EFFECT_CANNOT_ATTACK)
	e6:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
	e6:SetRange(LOCATION_FZONE)
	e6:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
	e6:SetTarget(s.atktarget)
	c:RegisterEffect(e6)
	if not s.global_check then
		s.global_check=true
		-- ①：这个回合没有召唤·特殊召唤的自己场上的「迷拟宝箱鬼」怪兽的攻击力上升自身的原本守备力数值。②：双方各自只要自身场上有里侧表示怪兽存在，不能把怪兽召唤，不能用这个回合特殊召唤的怪兽攻击宣言。③：自己主要阶段才能发动。从自己的卡组·墓地把1只「迷拟宝箱鬼」怪兽加入手卡。
		local ge1=Effect.CreateEffect(c)
		ge1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		ge1:SetCode(EVENT_SUMMON_SUCCESS)
		ge1:SetOperation(s.checkop)
		-- 注册监听通常召唤成功事件的全局持续效果
		Duel.RegisterEffect(ge1,0)
		local ge2=ge1:Clone()
		ge2:SetCode(EVENT_SPSUMMON_SUCCESS)
		-- 注册监听特殊召唤成功事件的全局持续效果
		Duel.RegisterEffect(ge2,0)
	end
end
-- 全局状态记录处理：为本回合通常召唤或特殊召唤出场的怪兽打上回合内有效标记，若为特殊召唤则额外打上特召标记
function s.checkop(e,tp,eg,ep,ev,re,r,rp)
	local tc=eg:GetFirst()
	while tc do
		tc:RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD-RESET_TEMP_REMOVE+RESET_PHASE+PHASE_END,0,1)
		if tc:IsSummonType(SUMMON_TYPE_SPECIAL) then
			tc:RegisterFlagEffect(id+1,RESET_EVENT+RESETS_STANDARD-RESET_TEMP_REMOVE+RESET_PHASE+PHASE_END,0,1)
		end
		tc=eg:GetNext()
	end
end
-- 效果①的适用对象过滤：筛选本回合未被打上召唤·特殊召唤标记的「迷拟宝箱鬼」怪兽
function s.atktg(e,c)
	return c:IsSetCard(0x1b7) and c:GetFlagEffect(id)==0
end
-- 效果①的攻击力增益计算：返回目标怪兽自身的原本守备力数值
function s.atkval(e,c)
	return c:GetBaseDefense()
end
-- 效果②的禁止攻击适用对象判断：检查怪兽是否本回合特殊召唤且其控制者场上有里侧表示怪兽
function s.atktarget(e,c)
	-- 返回该怪兽带有本回合特召标记且其控制者怪兽区存在里侧表示怪兽的判断结果
	return c:GetFlagEffect(id+1)>0 and Duel.IsExistingMatchingCard(Card.IsFacedown,c:GetControler(),LOCATION_MZONE,0,1,nil)
end
-- 效果②限制己方通常召唤的条件检查：判断己方怪兽区是否存在里侧表示怪兽
function s.effcon1(e)
	local tp=e:GetHandlerPlayer()
	-- 检查己方怪兽区是否至少有1只里侧表示怪兽
	return Duel.IsExistingMatchingCard(Card.IsFacedown,tp,LOCATION_MZONE,0,1,nil)
end
-- 效果②限制对方通常召唤的条件检查：判断对方怪兽区是否存在里侧表示怪兽
function s.effcon2(e)
	local tp=e:GetHandlerPlayer()
	-- 检查对方怪兽区是否至少有1只里侧表示怪兽
	return Duel.IsExistingMatchingCard(Card.IsFacedown,tp,0,LOCATION_MZONE,1,nil)
end
-- 过滤函数：筛选可加入手卡的「迷拟宝箱鬼」怪兽
function s.thfilter(c)
	return c:IsSetCard(0x1b7) and c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
end
-- 效果③的目标检查：确认卡组或墓地存在可加入手卡的「迷拟宝箱鬼」怪兽并声明检索操作信息
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己卡组或墓地是否存在至少1只满足条件的「迷拟宝箱鬼」怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil) end
	-- 声明将从自己卡组或墓地把1张卡加入手卡的操作信息
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK+LOCATION_GRAVE)
end
-- 效果③的处理：从自己卡组·墓地选择1只「迷拟宝箱鬼」怪兽加入手卡并给对方确认
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 发送提示，让玩家选择要加入手卡的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 从自己卡组或墓地中经过王家长眠之谷过滤后选择1只「迷拟宝箱鬼」怪兽
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.thfilter),tp,LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil)
	-- 若成功选中并将该卡加入手卡，则继续执行确认处理
	if g:GetCount()>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)~=0 then
		-- 将加入手卡的怪兽展示给对方确认
		Duel.ConfirmCards(1-tp,g)
	end
end
