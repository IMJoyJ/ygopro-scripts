--誘惑の鏡壁
local s,id,o=GetID()
-- 登记「鹰身女郎」卡名记述，并注册这张永续陷阱的发动效果及持续适用/诱发效果。
function s.initial_effect(c)
	-- 在卡的数据中登记记述了「鹰身女郎」（76812113）的卡名。
	aux.AddCodeList(c,76812113)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- 只要自己场上有「鹰身女郎」或「亚马逊」怪兽存在，对方场上的怪兽变为表侧攻击表示。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_SET_POSITION)
	e2:SetRange(LOCATION_SZONE)
	e2:SetTargetRange(0,LOCATION_MZONE)
	e2:SetCondition(s.poscon)
	e2:SetValue(POS_FACEUP_ATTACK)
	c:RegisterEffect(e2)
	-- 只要自己场上有「鹰身女郎」或「亚马逊」怪兽存在，可以攻击的对方怪兽必须作出攻击。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetCode(EFFECT_MUST_ATTACK)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCondition(s.poscon)
	e3:SetTargetRange(0,LOCATION_MZONE)
	c:RegisterEffect(e3)
	-- 自己场上有「鹰身女郎」或「亚马逊」怪兽存在，对方怪兽的攻击宣言时才能发动。那只攻击怪兽的攻击力变成一半。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,2))
	e4:SetCategory(CATEGORY_ATKCHANGE)
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e4:SetRange(LOCATION_SZONE)
	e4:SetCode(EVENT_ATTACK_ANNOUNCE)
	e4:SetCondition(s.atkcon)
	e4:SetOperation(s.atkop)
	c:RegisterEffect(e4)
	-- 1回合1次，自己·对方的准备阶段才能发动。从自己墓地·除外状态的卡之中把这张卡名以外的1张有「鹰身女郎」的卡名记述的魔法·陷阱卡在自己场上盖放。
	local e5=Effect.CreateEffect(c)
	e5:SetDescription(aux.Stringid(id,1))
	e5:SetCategory(CATEGORY_SSET)
	e5:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e5:SetCode(EVENT_PHASE+PHASE_STANDBY)
	e5:SetRange(LOCATION_SZONE)
	e5:SetCountLimit(1)
	e5:SetTarget(s.settg)
	e5:SetOperation(s.setop)
	c:RegisterEffect(e5)
end
-- 过滤函数：判断卡片是否为表侧表示的「鹰身女郎」或「亚马逊」怪兽。
function s.cfilter(c)
	return c:IsFaceup() and (c:IsCode(76812113) or c:IsSetCard(0x4) and c:IsType(TYPE_MONSTER))
end
-- 永续效果适用条件函数：检查自己场上是否存在表侧表示的「鹰身女郎」或「亚马逊」怪兽。
function s.poscon(e)
	-- 检查自己场上是否存在至少1张满足s.cfilter条件的卡。
	return Duel.IsExistingMatchingCard(s.cfilter,e:GetHandlerPlayer(),LOCATION_ONFIELD,0,1,nil)
end
-- 攻击宣言时效果的发动条件函数：判断攻击怪兽是否为对方控制，且自己场上有「鹰身女郎」或「亚马逊」怪兽存在。
function s.atkcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前攻击宣言的怪兽是否由对方控制，并同时满足s.poscon条件。
	return Duel.GetAttacker():IsControler(1-tp) and s.poscon(e)
end
-- 攻击宣言时效果的处理函数：若攻击怪兽仍在战斗中，将其攻击力改为当前数值的一半（向上取整）。
function s.atkop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前正在进行攻击宣言的怪兽。
	local ac=Duel.GetAttacker()
	if not ac:IsRelateToBattle() then return end
	local atk=ac:GetAttack()
	-- 那只攻击怪兽的攻击力变成一半（向上取整）。
	local e2=Effect.CreateEffect(e:GetHandler())
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_SET_ATTACK_FINAL)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e2:SetReset(RESET_EVENT+RESETS_STANDARD)
	e2:SetValue(math.ceil(atk/2))
	ac:RegisterEffect(e2)
end
-- 过滤函数：筛选非本卡名的、记述了「鹰身女郎」卡名且可盖放的表侧除外或墓地中的魔法·陷阱卡。
function s.setfilter(c)
	-- 检查卡片是否为表侧或墓地状态、不是本卡名且效果文本中记述了「鹰身女郎」（76812113）。
	return c:IsFaceupEx() and not c:IsCode(id) and aux.IsCodeListed(c,76812113)
		and c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsSSetable()
end
-- 准备阶段效果的目标设定函数：检查自己墓地或除外区是否存在满足盖放条件的魔法·陷阱卡。
function s.settg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动可行性检查：确认自己墓地或除外区是否存在至少1张满足s.setfilter条件的卡。
	if chk==0 then return Duel.IsExistingMatchingCard(s.setfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil) end
end
-- 准备阶段效果的处理函数：从自己墓地或除外状态中选择1张符合条件（且不受王家长眠之谷限制）的魔法·陷阱卡盖放到自己场上。
function s.setop(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己玩家发送「请选择要盖放的卡」的选择提示。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)  --"请选择要盖放的卡"
	-- 从自己墓地或除外状态中选择1张满足s.setfilter条件且不受王家长眠之谷影响的卡。
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.setfilter),tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,nil)
	local tc=g:GetFirst()
	if tc then
		-- 将选中的魔法·陷阱卡盖放到自己场上。
		Duel.SSet(tp,tc)
	end
end
