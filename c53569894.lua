--光のピラミッド
-- 效果：
-- 自己场上表侧表示存在的这张卡从场上离开的场合，自己场上存在的「斯芬克斯·安德鲁」和「斯芬克斯·迪蕾雅」破坏并从游戏中除外。
function c53569894.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- 自己场上表侧表示存在的这张卡从场上离开的场合，监听离场前状态以记录该卡是否处于效果无效或未就绪状态
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_CONTINUOUS+EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e2:SetCode(EVENT_LEAVE_FIELD_P)
	e2:SetOperation(c53569894.checkop)
	c:RegisterEffect(e2)
	-- 自己场上表侧表示存在的这张卡从场上离开的场合，自己场上存在的「斯芬克斯·安德鲁」和「斯芬克斯·迪蕾雅」破坏并从游戏中除外。（提示：e3是不入连锁的EFFECT_TYPE_CONTINUOUS效果，第17行的SetCategory冗余无效）
	local e3=Effect.CreateEffect(c)
	-- 冗余属性设置[Info / YGO402]：e3为不入连锁的EFFECT_TYPE_CONTINUOUS效果，在ocgcore中SetCategory仅用于入连锁效果的分类查询与连锁响应判定，此处设置CATEGORY_DESTROY+CATEGORY_REMOVE不产生实际效果，可删除
	e3:SetCategory(CATEGORY_DESTROY+CATEGORY_REMOVE)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e3:SetCode(EVENT_LEAVE_FIELD)
	e3:SetLabelObject(e2)
	e3:SetOperation(c53569894.leave)
	c:RegisterEffect(e3)
end
-- 过滤自己场上表侧表示的「斯芬克斯·安德鲁」或「斯芬克斯·迪蕾雅」
function c53569894.filter(c)
	return c:IsFaceup() and c:IsCode(15013468,51402177)
end
-- 在离场前检查自身是否处于效果被无效或未准备就绪（如发动被无效）的状态，并写入label供离场处理读取（0表示有效表侧离场）
function c53569894.checkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsDisabled() or not c:IsStatus(STATUS_EFFECT_ENABLED) then
		e:SetLabel(1)
	else e:SetLabel(0) end
end
-- 在自身离场时读取离场前记录的状态，若原本在自己场上表侧表示且未被无效，则破坏并除外自己场上指定的两只斯芬克斯怪兽
function c53569894.leave(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if e:GetLabelObject():GetLabel()==0 and c:IsPreviousControler(tp) then
		-- 获取自己场上所有表侧表示的「斯芬克斯·安德鲁」和「斯芬克斯·迪蕾雅」
		local g=Duel.GetMatchingGroup(c53569894.filter,tp,LOCATION_ONFIELD,0,nil)
		-- 将目标怪兽因效果破坏并直接送往除外区
		Duel.Destroy(g,REASON_EFFECT,LOCATION_REMOVED)
	end
end
